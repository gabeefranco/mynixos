
# Special
background='#fdf6e3'
foreground='#657b83'
cursor='#586e75'

# Colors
color0='#eee8d5'
color1='#dc322f'
color2='#859900'
color3='#b58900'
color4='#268bd2'
color5='#d33682'
color6='#2aa198'
color7='#073642'
color8='#fdf6e3'
color9='#cb4b16'
color10='#93a1a1'
color11='#839496'
color12='#657b83'
color13='#6c71c4'
color14='#586e75'
color15='#002b36'

# FZF colors
export FZF_DEFAULT_OPTS="
    $FZF_DEFAULT_OPTS
    --color fg:7,bg:0,hl:1,fg+:232,bg+:1,hl+:255
    --color info:7,prompt:2,spinner:1,pointer:232,marker:1
"

# Fix LS_COLORS being unreadable.
export LS_COLORS="${LS_COLORS}:su=30;41:ow=30;42:st=30;44:"
