#!/bin/bash
cd "$(dirname "$0")"
echo "正在更新 EM06 Signal Monitor Plasmoid..."
(kpackagetool5 -t Plasma/Applet -u package || kpackagetool5 -t Plasma/Applet -i package)
echo "正在清理 Plasma 缓存..."
rm -rf ~/.cache/qmlcache/* ~/.cache/plasma*
echo "正在重启 plasmashell..."
killall plasmashell && kstart5 plasmashell &
echo "更新完成！"