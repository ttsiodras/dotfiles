#!/bin/bash
# Ensure /usr/bin is on PATH at X start (some BSD display managers start X with
# a minimal PATH). Harmless on Linux where it is already present.
export PATH=/usr/bin:$PATH

# X Fonts (Xft.dpi comes from ~/.Xresources.local, merged by ~/.xprofile)
XFT_SETTINGS="
Xft.antialias:  1
Xft.autohint:   0
Xft.hinting:    1
Xft.hintstyle:  hintfull
Xft.lcdfilter:  lcddefault
Xft.rgba:       rgb
" 
echo "$XFT_SETTINGS" | xrdb -merge > /dev/null 2>&1

# My X11 settings. GDM sources ~/.xprofile automatically; startx doesn't, so we
# source it here. ~/.xprofile merges ALL X resources (.Xresources, .Xdefaults,
# .Xresources.local) so GDM and startx end up identical.
[ -f "$HOME/.xprofile" ] && . "$HOME/.xprofile"

# Being able to lock is useful
# xscreensaver &

# Job requirements... mehS
#skype &

# Make sure you launch your X11 with 'ssh-agent startx'
#xterm -e '/usr/bin/ssh-add' &

# Common GNOME/Xsel clipboard
# (...or you could just add these lines to a new file,
#  named, say, 40-autocutsel in the directory:
#    /etc/X11/xinit/xinitrc.d/
autocutsel -fork &
autocutsel -selection PRIMARY -fork &

# Set backlight and stop the stupid udisks Arch service
#
# ( sleep 2 ; echo 57000 | sudo tee /sys/class/backlight/intel_backlight/brightness ; sudo systemctl stop udisks2.service ) &

# CAPS LOCK must be set to ESCAPE (Vim)
setxkbmap -option ctrl:nocaps us
# setxkbmap us,gr -option ctrl:nocaps,grp:shifts_toggle

# Machine-local overrides, kept out of the repo: extra layouts, a different mod
# key, etc. Same idea as .Xresources.local for X resources. Sourced here, before
# the xmodmap block below, because setxkbmap rebuilds the keymap and would
# discard xmodmap changes made before it.
[ -f "$HOME/.xinitrc.local" ] && . "$HOME/.xinitrc.local"

# For i3, Alt is a horrendous choice if you are Greek.
# So set mod3 to the Cmd key.
# And to avoid xmodmap failing, remove Super_L from other mod...
#
# xmodmap -e "remove mod1 = Super_L"
# xmodmap -e "remove mod2 = Super_L"
# xmodmap -e "remove mod3 = Super_L"
# xmodmap -e "remove mod4 = Super_L"
# xmodmap -e "remove mod5 = Super_L"
# xmodmap -e "add mod3 = Super_L"

# A terminal is always nice - esp. for i3 and a bad 'mod' setting...
( sleep 2 ; i3-msg 'workspace 1' ; xterm ) &

# I live in i3, and I need some automation
( sleep 1 ; i3-msg "workspace 10; exec xterm -e $HOME/bin.local/genesis.sh" ) &

"$HOME"/bin.local/backgrounds.pl &
disown

# Nice background in space
#/usr/local/bin/xlivebg &
# disown

# Protect my eyes...
redshift &
disown

# Lead on, window manager...
# Make sure whichever of the lines below you choose actually points to existing files

#/usr/local/bin/xlivebg &
#disown

# Signal-desktop was not showing the file attach dialog... and flameshot stopped working, too
export XDG_CURRENT_DESKTOP=i3
export XDG_SESSION_TYPE=x11
systemctl --user import-environment DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
systemctl --user restart xdg-desktop-portal.service xdg-desktop-portal-gtk.service

"$HOME"/bin/brightScreen.sh 12000

#. /etc/X11/Xsession
exec /usr/bin/i3 --shmlog-size 0
#exec /usr/bin/icewm-session
#exec /usr/bin/lxsession
