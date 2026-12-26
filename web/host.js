/* Restore Bay host adapter: Playgama Bridge, GameMonetize and CrazyGames.
 * Loaded before the Godot engine starts. Exposes window.RestoreBayHost. */
(function () {
  'use strict';
  var q = new URLSearchParams(location.search);
  var cfg = window.RB_PORTAL_CONFIG || {};
  var rawRAF = window.requestAnimationFrame ? window.requestAnimationFrame.bind(window) : function (cb) { return setTimeout(function () { cb(performance.now()); }, 16); };
  var rawCAF = window.cancelAnimationFrame ? window.cancelAnimationFrame.bind(window) : clearTimeout;
  var rafQueue = [];

  var H = window.RestoreBayHost = {
    ready: false, mode: 'local', platformId: '', bridge: null, events: [],
    usesStorage: false, cloudProfile: '', rewardedSupported: false, interstitialSupported: false,
    audioEnabled: true, paused: false, language: 'en', rewardPending: false, startAdShown: false,
    saveTimer: 0, pendingSave: '', _initPromise: null, cgReady: false, gmReady: false, lastGesture: 0
  };

  // A host pause stops the rendering loop and all engine callbacks until resume.
  window.requestAnimationFrame = function (cb) {
    if (!H.ready || !H.paused) return rawRAF(cb);
    rafQueue.push(cb);
    return -rafQueue.length;
  };
  window.cancelAnimationFrame = function (id) {
    if (id < 0) { rafQueue[-id - 1] = null; return; }
    rawCAF(id);
  };

  function flushFrames() {
    var queued = rafQueue;
    rafQueue = [];
    for (var i = 0; i < queued.length; i++) {
      if (queued[i]) rawRAF(queued[i]);
    }
  }

  function notify(name, data, immediate) {
    var ev = { name: name, data: data || {} };
    if (immediate && window.RestoreBayGodot && typeof window.RestoreBayGodot.onEvent === 'function') {
      try { window.RestoreBayGodot.onEvent(JSON.stringify(ev)); return; } catch (e) { /* queue below */ }
    }
    if (H.events.length < 64) H.events.push(ev);
  }

  H.poll = function () {
    if (!H.events.length) return '';
    var out = JSON.stringify(H.events);
    H.events = [];
    return out;
  };

  H.info = function () {
    return {
      ready: H.ready, mode: H.mode, platform: H.platformId, hosted: H.mode !== 'local',
      usesStorage: H.usesStorage, rewardedSupported: H.rewardedSupported,
      interstitialSupported: H.interstitialSupported, audioEnabled: H.audioEnabled,
      paused: H.paused, language: H.language
    };
  };

  H.applyHostPause = function (isPaused) {
    isPaused = !!isPaused;
    if (H.paused === isPaused) return;
    H.paused = isPaused;
    if (isPaused) H.flushSave();
    notify('pause', { paused: isPaused }, true);
    if (!isPaused) flushFrames();
  };

  H.applyAudio = function (enabled) {
    enabled = !!enabled;
    if (H.audioEnabled === enabled) return;
    H.audioEnabled = enabled;
    notify('audio', { enabled: enabled }, true);
  };

  H.flushSave = function () {
    if (!H.pendingSave) return;
    var value = H.pendingSave;
    H.pendingSave = '';
    if (H.saveTimer) { clearTimeout(H.saveTimer); H.saveTimer = 0; }
    if (H.mode === 'bridge' && H.bridge) {
      H.bridge.storage.set(['profile'], [value]).catch(function (e) { console.warn('[RB] save failed', e); });
    } else if (H.mode === 'crazygames' && H.cgReady && window.CrazyGames && window.CrazyGames.SDK && window.CrazyGames.SDK.data) {
      try { window.CrazyGames.SDK.data.setItem('profile', value); } catch (e) { /* ignore */ }
    }
  };

  H.saveProfile = function (json) {
    if (!H.usesStorage) return;
    H.pendingSave = json;
    if (H.saveTimer) clearTimeout(H.saveTimer);
    H.saveTimer = setTimeout(H.flushSave, 500);
  };

  H.gameReady = function () {
    if (H.mode === 'bridge' && H.bridge) {
      try { H.bridge.setGameLoadingProgress(100); } catch (e) {}
      try { H.bridge.platform.sendMessage('game_ready'); } catch (e) {}
    }
    if (H.mode === 'gamemonetize' && typeof sdk !== 'undefined' && sdk.showBanner) {
      // Pre-roll happens on the first Start shift tap; do not interrupt the menu.
    }
  };

  H.sendMessage = function (name, data) {
    if (H.mode === 'bridge' && H.bridge) {
      try { H.bridge.platform.sendMessage(name, data || undefined); } catch (e) {}
    } else if (H.mode === 'crazygames' && H.cgReady) {
      try {
        var game = window.CrazyGames.SDK.game;
        if (name === 'level_started') game.gameplayStart();
        else if (name === 'level_completed' || name === 'level_failed') game.gameplayStop();
        else if (name === 'level_paused') game.gameplayStop();
        else if (name === 'level_resumed') game.gameplayStart();
      } catch (e) {}
    }
  };

  H.showInterstitial = function () {
    if (H.mode === 'bridge' && H.bridge) {
      if (H.bridge.advertisement && H.bridge.advertisement.isInterstitialSupported) {
        try { H.bridge.advertisement.showInterstitial('level_completed'); } catch (e) {}
      }
      return;
    }
    if (H.mode === 'gamemonetize') {
      if (typeof sdk !== 'undefined' && typeof sdk.showBanner === 'function') {
        try { sdk.showBanner(); } catch (e) {}
      }
      return;
    }
    if (H.mode === 'crazygames' && H.cgReady) {
      try {
        window.CrazyGames.SDK.ad.requestAd('midgame', {
          adStarted: function () {}, adFinished: function () {}, adError: function () {}
        });
      } catch (e) {}
    }
  };

  // Called when the player taps Start shift. Only ad networks that require a pre-roll use it.
  H.requestStartAd = function () {
    if (H.startAdShown) return;
    H.startAdShown = true;
    if (H.mode === 'gamemonetize') H.showInterstitial();
  };

  function finishReward(ok) {
    if (!H.rewardPending) return;
    H.rewardPending = false;
    notify('ad_result', { kind: 'rewarded', ok: !!ok });
  }

  H.showRewarded = function () {
    if (H.rewardPending) return;
    if (H.mode === 'bridge' && H.bridge) {
      if (!H.rewardedSupported || !H.bridge.advertisement) { notify('ad_result', { kind: 'rewarded', ok: false }); return; }
      H.rewardPending = true;
      try { H.bridge.advertisement.showRewarded('coins_bonus'); }
      catch (e) { finishReward(false); }
      return;
    }
    if (H.mode === 'gamemonetize') {
      if (!H.rewardedSupported || typeof sdk === 'undefined' || !sdk.showRewarded) { notify('ad_result', { kind: 'rewarded', ok: false }); return; }
      try { if (sdk.rewardedReady && !sdk.rewardedReady()) { notify('ad_result', { kind: 'rewarded', ok: false }); return; } } catch (e) {}
      H.rewardPending = true;
      try {
        Promise.resolve(sdk.showRewarded()).then(function (res) {
          finishReward(!!(res && res.rewarded));
        }).catch(function () { finishReward(false); });
      } catch (e) { finishReward(false); }
      return;
    }
    if (H.mode === 'crazygames' && H.cgReady) {
      H.rewardPending = true;
      try {
        window.CrazyGames.SDK.ad.requestAd('rewarded', {
          adStarted: function () {},
          adFinished: function () { finishReward(true); },
          adError: function () { finishReward(false); }
        });
      } catch (e) { finishReward(false); }
      return;
    }
    notify('ad_result', { kind: 'rewarded', ok: false });
  };

  function initBridge(b) {
    H.bridge = b;
    H.mode = 'bridge';
    H.usesStorage = true;
    var p = b.platform || {};
    H.platformId = p.id || 'playgama';
    H.language = p.language || 'en';
    H.audioEnabled = p.isAudioEnabled !== false;
    H.paused = p.isPaused === true;
    var E = b.EVENT_NAME || {};
    if (p.on && E.PAUSE_STATE_CHANGED) p.on(E.PAUSE_STATE_CHANGED, function (v) { H.applyHostPause(v); });
    if (p.on && E.AUDIO_STATE_CHANGED) p.on(E.AUDIO_STATE_CHANGED, function (v) { H.applyAudio(v); });
    var ad = b.advertisement;
    H.rewardedSupported = !!(ad && ad.isRewardedSupported);
    H.interstitialSupported = !!(ad && ad.isInterstitialSupported);
    if (ad && ad.on && E.REWARDED_STATE_CHANGED) {
      ad.on(E.REWARDED_STATE_CHANGED, function (state) {
        if (state === 'rewarded') finishReward(true);
        else if (state === 'closed' || state === 'failed') finishReward(false);
      });
    }
    var loadProfile = Promise.resolve('');
    try {
      loadProfile = b.storage.get(['profile']).then(function (d) {
        return (d && d[0]) ? String(d[0]) : '';
      }).catch(function () { return ''; });
    } catch (e) {}
    return loadProfile.then(function (profile) {
      H.cloudProfile = profile;
    });
  }

  function loadScript(src, id) {
    return new Promise(function (resolve, reject) {
      if (id && document.getElementById(id)) { resolve(); return; }
      var s = document.createElement('script');
      if (id) s.id = id;
      s.src = src;
      s.onload = function () { resolve(); };
      s.onerror = function () { reject(new Error('load failed: ' + src)); };
      document.head.appendChild(s);
    });
  }

  function initGameMonetize() {
    H.mode = 'gamemonetize';
    H.usesStorage = false;
    H.audioEnabled = true;
    window.SDK_OPTIONS = {
      gameId: cfg.gamemonetize || '',
      onEvent: function (ev) {
        var n = ev && ev.name;
        if (n === 'SDK_GAME_PAUSE') H.applyHostPause(true);
        else if (n === 'SDK_GAME_START') H.applyHostPause(false);
        else if (n === 'SDK_READY') {
          H.gmReady = true;
          H.rewardedSupported = !!(window.sdk && window.sdk.rewardedReady);
        } else if (n === 'SDK_REWARDED_GRANTED') finishReward(true);
        else if (n === 'SDK_REWARDED_SKIPPED') finishReward(false);
      }
    };
    return loadScript('https://api.gamemonetize.com/sdk.js', 'gamemonetize-sdk').then(function () {
      H.gmReady = true;
      H.rewardedSupported = !!(window.sdk && typeof window.sdk.showRewarded === 'function');
      H.interstitialSupported = !!(window.sdk && typeof window.sdk.showBanner === 'function');
    }).catch(function () {
      H.rewardedSupported = false;
      H.interstitialSupported = false;
    });
  }

  function initCrazyGames() {
    H.mode = 'crazygames';
    return loadScript('https://sdk.crazygames.com/crazygames-sdk-v3.js').then(function () {
      if (!window.CrazyGames || !window.CrazyGames.SDK) throw new Error('CrazyGames SDK unavailable');
      return window.CrazyGames.SDK.init();
    }).then(function () {
      var sdk = window.CrazyGames.SDK;
      H.cgReady = true;
      H.usesStorage = !!(sdk.data && sdk.data.getItem);
      H.platformId = 'crazygames';
      H.rewardedSupported = true;
      H.interstitialSupported = true;
      if (sdk.data && sdk.data.getItem) {
        try {
          var p = sdk.data.getItem('profile');
          if (p) H.cloudProfile = String(p);
        } catch (e) {}
      }
    }).catch(function (e) {
      console.warn('[RB] CrazyGames SDK failed', e);
      H.mode = 'local';
      H.usesStorage = false;
      H.rewardedSupported = false;
      H.interstitialSupported = false;
    });
  }

  H.init = function () {
    if (H._initPromise) return H._initPromise;
    H._initPromise = (function () {
      var portal = q.get('portal') || '';
      var forceGM = portal === 'gm';
      var forceCG = portal === 'crazygames';
      var maybeGM = /gamemonetize/i.test(location.hostname);
      var steps = Promise.resolve();
      var skipBridge = forceGM || forceCG || maybeGM;
      var openBridge = function () {
        return Promise.resolve().then(function () {
          if (window.bridge && window.bridge.initialize) return;
          return loadScript('playgama-bridge.js', 'rb-local-bridge');
        }).then(function () {
          if (!window.bridge || !window.bridge.initialize) throw new Error('no Bridge runtime');
          window.bridge.engine = 'godot-4';
          return window.bridge.initialize();
        }).then(function () {
          return initBridge(window.bridge);
        }).catch(function (e) {
          console.warn('[RB] Playgama Bridge unavailable, using local mode', e);
          window.bridge = null;
          H.mode = 'local';
          H.usesStorage = false;
          H.rewardedSupported = false;
          H.interstitialSupported = false;
        });
      };
      if (!skipBridge) {
        steps = steps.then(openBridge);
      }
      return steps.then(function () {
        if (!skipBridge && H.mode === 'bridge') return;
        if (forceGM || maybeGM) return initGameMonetize().then(function () { H.ready = true; });
        if (forceCG || /(^|\.)crazygames\./i.test(location.hostname)) return initCrazyGames().then(function () { H.ready = true; });
        H.mode = 'local';
        H.ready = true;
      });
    })().then(function () {
      H.ready = true;
      if (H.mode !== 'bridge' && !H.mode.startsWith('bridge')) {
        document.addEventListener('visibilitychange', function () {
          H.applyHostPause(!!document.hidden);
        });
      }
      window.addEventListener('pointerdown', function () { H.lastGesture = Date.now(); }, true);
      window.addEventListener('contextmenu', function (e) { e.preventDefault(); });
      return H.info();
    });
    return H._initPromise;
  };
})();
