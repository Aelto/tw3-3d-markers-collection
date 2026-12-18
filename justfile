# expects a linux environment, if you're on windows you can use WSL to run
# the recipes.

modular := "./release/modular"
allinone := "./release/all-in-one"
precompiled := "./release/precompiled"

release: release-purge release-prepare-dependencies release-prepare-dlc && release-make-all-in-one release-make-precompiled release-zip
  cp -r mod3dmarkerscollection_activequest {{modular}}/mods
  cp -r mod3dmarkerscollection_questsavailable {{modular}}/mods
  cp -r mod3dmarkerscollection_fasttravels {{modular}}/mods
  cp -r mod3dmarkerscollection_unexploredpoi {{modular}}/mods
  cp -r mod3dmarkerscollection_merchants {{modular}}/mods
  cp -r mod3dmarkerscollection_noticeboards {{modular}}/mods
  cp -r mod3dmarkerscollection_stashes {{modular}}/mods
  cp -r mod3dmarkerscollection_roach {{modular}}/mods
  cp -r mod3dmarkerscollection_shared {{modular}}/mods

release-purge:
  rm -rf ./release
  mkdir ./release
  mkdir -p {{modular}}/mods
  mkdir -p {{allinone}}/mods
  mkdir -p {{precompiled}}/mods

release-prepare-dlc:
  cp -r markerscollection_icons/packed/dlc {{modular}}/dlc/

release-prepare-dependencies:
  cp -r tw3-shared-utils/mod_sharedutils_oneliners {{modular}}/mods/mod_sharedutils_oneliners

# builds the "all in one" version of the release by using the "modular" release
release-make-all-in-one:
  mkdir -p {{allinone}}/mods/mod3dmarkerscollection_allinone/content/scripts/markerscollection
  cp -r {{modular}}/mods/**/content/scripts/markerscollection {{allinone}}/mods/mod3dmarkerscollection_allinone/content/scripts/
  cp -r {{modular}}/mods/mod_sharedutils_oneliners {{allinone}}/mods
  cp -r {{modular}}/dlc {{allinone}}/

precompiled_mod := precompiled + "/mods/mod3dmarkerscollection_precompiled"
precompiled_scripts := precompiled + "/mods/mod3dmarkerscollection_precompiled/content/scripts"
precompiled_blob := precompiled_mod + "/content/precompiled.rsblob"

release-make-precompiled: && release-make-precompiled-blob-run
  # 1) purge
  @rm -rf {{precompiled}}
  @mkdir -p {{precompiled_mod}}/content/scripts
  # 2) merge & copy scripts from the modular version
  @cp -r {{modular}}/mods/**/content/scripts/markerscollection {{precompiled_mod}}/content/scripts/
  @cp -r {{modular}}/dlc {{precompiled}}/
  # 3) generate the precompiled blob
  @rm -f {{precompiled_blob}}
  #    - wcc_lite requires the current working directory to be inside redkit

# it's kinda difficult to figure out how to run commands with variable paths using
# just while inside WSL, but these commands actually need to run windows tools
# like `wcc_lite.exe`
redkit := "D:/programs/Steam/steamapps/common/The Witcher 3 REDkit/bin/x64_RedKit"
precompiled_windows := "D:/dev/github/tw3-3d-markers-collection/release/precompiled/mods/mod3dmarkerscollection_precompiled"
# those scripts are the generated "dev scripts" from the shared-utils repo, basically
# a combination of the vanilla content0 & all of the sharedutils.
gamescripts := "D:/dev/github/tw3-shared-utils/dev-scripts"

release-make-precompiled-blob-run:
  @cmd.exe /c "just release-make-precompiled-blob"
  mv {{precompiled_scripts}}/blob.rsblob {{precompiled_blob}}
  cp info.json {{precompiled_mod}}/content
  cd {{precompiled}} && zip -r mod3dmarkerscollection_precompiled mods dlc

[windows]
release-make-precompiled-blob:
  cd "{{redkit}}" ; wcc_lite.exe compilescripts "{{gamescripts}}" -patch="{{precompiled_windows}}/content/scripts" -out "{{precompiled_windows}}/content"

release-zip:
  cd {{modular}} && zip -r mod3dmarkerscollection mods dlc
  cd {{allinone}} && zip -r mod3dmarkerscollection_allinone mods dlc


update-sharedutils:
  git submodule update --remote

[windows]
set shell := ["nu", "-c"]
