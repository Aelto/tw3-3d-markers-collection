# expects a linux environment, if you're on windows you can use WSL to run
# the recipes.

modular := "./release/modular"
allinone := "./release/all-in-one"

release: release-purge release-prepare-dependencies release-prepare-dlc && release-make-all-in-one release-zip
  cp -r mod3dmarkerscollection_activequest {{modular}}/mods
  cp -r mod3dmarkerscollection_fasttravels {{modular}}/mods
  cp -r mod3dmarkerscollection_unexploredpoi {{modular}}/mods
  cp -r mod3dmarkerscollection_merchants {{modular}}/mods
  cp -r mod3dmarkerscollection_roach {{modular}}/mods
  cp -r mod3dmarkerscollection_shared {{modular}}/mods

release-purge:
  rm -rf ./release
  mkdir ./release
  mkdir {{modular}}
  mkdir {{modular}}/mods
  mkdir {{allinone}}
  mkdir {{allinone}}/mods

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

release-zip:
  cd {{modular}} && zip -r mod3dmarkerscollection mods dlc
  cd {{allinone}} && zip -r mod3dmarkerscollection_allinone mods dlc

update-sharedutils:
  git submodule update --remote
