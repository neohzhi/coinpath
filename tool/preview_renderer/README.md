# Preview image renderer

Draws the Android 11-and-older widget-picker preview images (`cp_preview_*.png`) with sample data,
using the same sizes, colours and icon paths as the widget layouts.

    pip install pillow font-roboto
    python -c "from render import *; budgets('dark',[('Dining Out','RM18.00 over',100,'over')],'1 budget').save('out.png')"

Change the sample text/numbers in your own call, then copy the PNGs to
`android/app/src/main/res/drawable-nodpi` (light) and `drawable-night-nodpi` (dark).
If you change a layout (sizes, colours, spacing), update `render.py` to match.
