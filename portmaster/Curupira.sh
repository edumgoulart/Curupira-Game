#!/bin/bash
# Curupira: O Protetor da Floresta — script do PortMaster (R36S e outros portáteis ARM64).
# Roda o curupira.pck com o runtime Godot 4.7.1 do PortMaster, dentro do Westonpack.

# Preâmbulo do PortMaster
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/curupira
godot_runtime="godot_4.7.1"
godot_executable="godot471.$DEVICE_ARCH"
pck_filename="curupira.pck"

# Log em ports/curupira/log.txt (mandar para o Claude se der problema)
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Save do jogo fica em ports/curupira/conf/
CONFDIR="$GAMEDIR/conf/"
$ESUDO mkdir -p "${CONFDIR}"

# Monta o runtime do Weston (baixa sozinho se faltar)
weston_dir=/tmp/weston
$ESUDO mkdir -p "${weston_dir}"
weston_runtime="weston_pkg_0.2"
if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "Este port precisa do PortMaster atualizado. Veja https://portmaster.games/"
    sleep 5
    exit 1
  fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${weston_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}"
fi
$ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "${weston_dir}"

# Monta o runtime do Godot 4.7.1 (baixa sozinho se faltar)
godot_dir=/tmp/godot
$ESUDO mkdir -p "${godot_dir}"
if [ ! -f "$controlfolder/libs/${godot_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "Este port precisa do PortMaster atualizado. Veja https://portmaster.games/"
    sleep 5
    exit 1
  fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${godot_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${godot_dir}"
fi
$ESUDO mount "$controlfolder/libs/${godot_runtime}.squashfs" "${godot_dir}"

cd $GAMEDIR

# Controle: o gptokeyb transforma cada botão numa tecla do teclado do jogo
# (curupira.gptk), no layout Xbox do PC: A pula, B dash/voltar, X tiro, Y especial,
# L2 trava a mira, Start pausa, direcional e analógico andam e miram.
# Select + Start fecha o jogo.
# O Godot não lê o controle direto aqui: no PortMaster 2025.03 o modo que repassa o
# controle ("$GPTOKEYB2 ... -x") não sobe no ArkOS. Por isso não há CRUSTY_BLOCK_INPUT:
# é ele que deixaria as teclas do gptokeyb chegarem ao jogo bloqueadas.
$GPTOKEYB "$godot_executable" -c "$GAMEDIR/curupira.gptk" &

# Weston + Godot
$ESUDO env \
$weston_dir/westonwrap.sh headless noop kiosk crusty_x11egl \
XDG_DATA_HOME=$CONFDIR $godot_dir/$godot_executable \
--resolution ${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} -f \
--rendering-driver opengl3_es --audio-driver ALSA --main-pack $GAMEDIR/$pck_filename

# Limpeza
$ESUDO $weston_dir/westonwrap.sh cleanup
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}"
  $ESUDO umount "${godot_dir}"
fi
pm_finish
