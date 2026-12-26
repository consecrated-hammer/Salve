# Salve media

`DispelAlert.ogg` is Decursive's `Sounds/AfflictionAlert.ogg`, used under the
same GNU GPL v3-or-later license as Salve.

Decursive copyright (C) 2006-2025 John Wellesz. Source: Decursive 2.8.2,
<https://www.curseforge.com/wow/addons/decursive>.

`DispelAlert-10.ogg` to `DispelAlert-90.ogg` are the same sound at 10% to 90%
amplitude, made for Salve in December 2026 under the same license. WoW can't set
a volume per sound, so the Dispel volume slider picks one of these files. From
the repo root, for each step:

    ffmpeg -i Media/DispelAlert.ogg -af volume=0.5 -c:a libvorbis -q:a 4 Media/DispelAlert-50.ogg
