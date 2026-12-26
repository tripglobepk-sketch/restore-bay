"""Bake Gemini plates before Godot import. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageOps

src = Path('docs/plates')
out = Path('assets/studio')
out.mkdir(exist_ok=True)
for column, models in zip('abcd', [('hatch','pickup'), ('van','sedan'), ('coupe','suv'), ('classic','exotic')]):
    sheet = Image.open(src / f'{column}.jpg').convert('RGB')
    cabins = Image.open(src / f'cabin-{column}.jpg').convert('RGB')
    w = sheet.width
    for row, model in enumerate(models):
        y = round(row*w*0.67)
        plate = sheet.crop((0,y,w,round(w*(0.67+row*0.66))))
        # Remove only edge-connected whites, keeping chrome, plates and highlights.
        mask = plate.convert('L').point(lambda p: 255 if p > 240 else 0)
        ImageDraw.floodfill(mask,(0,0),128)
        mask = mask.point(lambda p: 0 if p == 128 else 255).filter(ImageFilter.MedianFilter(3))
        box = mask.getbbox()
        assert box and box[0] and box[1] and box[3] < plate.height, (model,box)
        plate.putalpha(mask.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(.7)))
        car = ImageOps.contain(plate.crop(box),(756,480),Image.Resampling.LANCZOS)
        result = Image.new('RGBA',(768,512))
        result.paste(car,((768-car.width)//2,(512-car.height)//2))
        result.save(out / f'{model}.png')
        t = cabins.width
        cabins.crop((9,row*t+9,t-9,(row+1)*t-9)).resize((640,640),Image.Resampling.LANCZOS).save(out / f'{model}_cab.jpg',quality=93)
        print(model, box, car.size)

bay = Image.open(src / 'bay.jpg')
height = int(bay.width*16/9)-2
# Reframe the ceiling and extend the foreground floor without changing car geometry.
horizon = int(height*.55)
frame = Image.new('RGB',(bay.width,height))
for name, fraction in [('bay',.41), ('showroom',.28)]:
    split = int(height*fraction)
    frame.paste(bay.crop((0,horizon-split,bay.width,horizon)))
    floor = bay.crop((0,horizon,bay.width,height))
    frame.paste(floor.resize((bay.width,height-split)),(0,split))
    frame.save(out / (name+'.jpg'),quality=94)
