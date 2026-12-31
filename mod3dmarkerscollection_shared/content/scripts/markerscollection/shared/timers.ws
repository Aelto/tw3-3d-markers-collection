
/// Timer that runs at a fast interval
@addMethod(W3PlayerWitcher)
timer function TDMC_intervalFast(dt: float, id: int) {
  if (this.TDMC_cache) {
    this.TDMC_cache.onIntervalFast();
  }
}

/// Timer that runs at a medium interval
@addMethod(W3PlayerWitcher)
timer function TDMC_intervalMedium(dt: float, id: int) {
  if (this.TDMC_cache) {
    this.TDMC_cache.onIntervalMedium();
  }
}

/// Timer that runs at a medium interval
@addMethod(W3PlayerWitcher)
timer function TDMC_initialize(dt: float, id: int) {
  if (
    theGame.IsLoadingScreenVideoPlaying()
    || theInput.GetContext() != 'Exploration'
  ) {
    this.AddTimer('TDMC_initialize', 1.0);
    return;
  }

  this.TDMC_cache = new TDMC_Cache in this;
  this.TDMC_cache.initialize();

  this.RemoveTimer('TDMC_intervalFast');
  this.AddTimer('TDMC_intervalFast', 5.0, true);

  this.RemoveTimer('TDMC_intervalMedium');
  this.AddTimer('TDMC_intervalMedium', 15.0, true);
}

@wrapMethod(W3PlayerWitcher)
function OnSpawned(spawnData : SEntitySpawnData) { // an event
  var result: bool;
  result = wrappedMethod(spawnData);

  this.AddTimer('TDMC_initialize', 5.0);

  return result;
}

@wrapMethod(CCommonMapManager)
function UpdateHud(mappinTag: name, mapPinType: name) {
  wrappedMethod(mappinTag, mapPinType);

  TDMC_CacheGet().cacheLocalMapPins();
}

@wrapMethod(CR4CommonMenu)
function OnClosingMenu() {
  var result: bool;
  result = wrappedMethod();	

  TDMC_CacheGet().cacheLocalMapPins();
  TDMC_CacheGet().onIntervalFast();
  
  return result;
}

@wrapMethod
function SetMapPinStatus(
  type: EMapPinStatus,
  tag: name,
  value: bool,
  dontChangeIfKnown: bool,
  dontChangeIfDiscovered: bool
) {
  wrappedMethod(type, tag, value, dontChangeIfKnown, dontChangeIfDiscovered);

  TDMC_CacheGet().cacheLocalMapPins();
  TDMC_CacheGet().onIntervalFast();
}

@wrapMethod
function EnableStaticMappin(
  tag : name,
  enable : bool,
  isFastTravelPoint : bool
) {
  wrappedMethod(tag, enable, isFastTravelPoint);

  TDMC_CacheGet().cacheLocalMapPins();
  TDMC_CacheGet().onIntervalFast();
}
