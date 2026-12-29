"""Style the Godot progress element without replacing its download callbacks."""
import re
import shutil
from pathlib import Path

root = Path("build/web")
page = root / "index.html"
html = page.read_text()
shutil.copyfile("game/coasts.png",root/"horizon.png")
shutil.copyfile("game/fonts/Cinzel.ttf",root/"title.ttf")
css = """
@font-face{font-family:Title;src:url(title.ttf)}
#status{isolation:isolate;background:#071119;overflow:hidden;color:#f6e9cf}
#status::before{position:absolute;content:"";width:max(100vw,304vh);height:max(100vw,304vh);background:url(horizon.png) center top/100% auto;top:0;right:-10%;z-index:-2}
#status::after{content:"";position:absolute;inset:0;background:linear-gradient(95deg,#040e19e8,#07141b66),linear-gradient(transparent,#08121d99);z-index:-1}
#mark{width:min(15vw,14vh);stroke:#eac58a;stroke-width:2;fill:none}
#brand{font:normal min(8vw,9vh) Title,serif;margin:3vh 0}
#stage{font:500 min(3.1vw,2.6vh) system-ui;letter-spacing:.12em}
#status-progress{position:relative;bottom:auto;accent-color:#eac58a;width:min(62vw,430px);height:5px;margin:2vh auto 3vh;background:#42494d;border:none}
#status-progress::-webkit-progress-bar{background:#42494d}
#status-progress::-webkit-progress-value{background:#eac58a}
"""
html=html.replace('<html lang="en">','<html lang="pt-BR">').replace('</style>',css+'</style>')
html=html.replace('<progress id="status-progress">','''<svg id="mark" viewBox="0 0 56 68" aria-hidden="true"><path d="M28 3 L53 35 39 55 V27 L17 55 3 35 28 3 M17 55 V27 L39 55 M28 41 V65"/></svg>
<div id="brand">SKJALDBORG</div><progress id="status-progress">''')
msg=re.search(r'msgid "LOADING"\s+msgstr "(.*?)"',Path("game/pt_BR.po").read_text()).group(1)
html=html.replace('</progress>','</progress><div id="stage">'+msg+'</div>')
html=html.replace('statusProgress.max = total;', 'statusProgress.max = total; document.getElementById("stage").textContent = "'+msg+'  ·  " + Math.min(100, Math.floor(current*100/total)) + "%";')
page.write_text(html)
(root/".nojekyll").touch()
