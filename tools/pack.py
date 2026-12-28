"""Pack CC0 Poly Haven scans into colour, tangent XY + height and AO + roughness maps."""
from PIL import Image
from pathlib import Path
import sys
root=Path(sys.argv[1])
out=Path('game/surfaces')
for name,alias in [('brown_mud_rocks_01','grit'),('brown_mud_02','soil'),('medieval_wood','oak'),('lichen_rock','gneiss'),('denim_fabric','weave'),('brown_leather','hide'),('rusty_metal_02','iron')]:
    def data(channel):
        im=Image.open(root/(name+'_'+channel+'.jpg')).convert('RGB')
        return im if alias in ['soil','grit','oak','gneiss'] else im.resize((512,512))
    diffuse=data('Diffuse')
    n=data('nor_gl')
    height=data('Displacement').convert('L')
    arm=data('arm')
    if alias in ('weave','iron','hide'):
        Image.merge('RGB',(n.getchannel(0),n.getchannel(1),height)).save(out/(alias+'_nh.webp'),quality=94)
        Image.merge('RGB',(arm.getchannel(0),arm.getchannel(1),diffuse.convert('L'))).save(out/(alias+'_ar.webp'),quality=92)
    else:
        diffuse.save(out/(alias+'.webp'),quality=92)
        Image.merge('RGB',(n.getchannel(0),n.getchannel(1),height)).save(out/(alias+'_nh.webp'),quality=95)
        arm.save(out/(alias+'_ar.webp'),quality=92)
