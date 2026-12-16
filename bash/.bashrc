# .bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
PS1='[\u@\h \W]\$ '

# Alias for mirror built-in screen
alias mirror='wl-mirror eDP-1'

# Alias for the openvpn connection to HELMo
alias helmovpn='sudo -p "Sudo password: " openvpn /home/trovalen/Documents/myFiles/school/helmoB2/VpnInfoCG-2025.ovpn'

# Alias for camera record script (when not using OBS)
alias record-camera='~/bin/record-camera'

# .NET Configurations
export DOTNET_ROOT="/home/trovalen/.dotnet"
export PATH="$PATH:$DOTNET_ROOT:$HOME/.dotnet/tools"

# JetBrains Toolbox
export PATH="$PATH:/home/trovalen/.local/share/JetBrains/Toolbox/scripts"

# Display the cool ASCII art with system information
fastfetch

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
