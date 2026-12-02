# Paper-motion resume (Blender -> Flutter)

assets/paper/*.webp   transparent animated clips (1280x720, ~24 fps) -> copy into your Flutter project
dart/paper_motion.dart  plays the clips and swaps in the real resume panel (needs resume_preview.dart)
blender/scene.py        procedural Blender (bpy) scene that renders the clips
blender/make_texture.py makes the page texture (replace with page 1 of your real resume PDF as PNG)
blender/resume_paper.blend  the scene, flat paper state (open in Blender to tweak lighting/bin)
preview.mp4             all four clips on your dark background

Re-render (Python 3.13):
  pip install bpy numpy pillow
  python blender/make_texture.py page.png          # or use your own 1240x1754 PNG of the resume
  python blender/scene.py -- --texture page.png --out render --clips open,close,share,download \
         --res 1280x720 --samples 16
  (then encode each render/<clip>/f####.png sequence to animated WebP with alpha, 42 ms/frame, loop=1)
