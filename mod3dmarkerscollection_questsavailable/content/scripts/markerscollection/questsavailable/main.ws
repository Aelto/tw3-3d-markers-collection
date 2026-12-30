@addField(TDMC_Cache)
var questsavailable_oneliners: array<TDMCQA_Oneliner>;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.questsavailable_oneliners.Clear();
  this.questsavailable_oneliners.PushBack((new TDMCQA_Oneliner in this).prepare(
    "icon_quest_available.png",
    'QuestAvailable',
    this.local_map_pins
  ));
  this.questsavailable_oneliners.PushBack((new TDMCQA_Oneliner in this).prepare(
    "icon_quest_available_hos.png",
    'QuestAvailableHoS',
    this.local_map_pins
  ));
  this.questsavailable_oneliners.PushBack((new TDMCQA_Oneliner in this).prepare(
    "icon_quest_available_baw.png",
    'QuestAvailableBaW',
    this.local_map_pins
  ));
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  var k: int;
  wrappedMethod();

  for (k = 0; k < this.questsavailable_oneliners.Size(); k += 1) {
    this.questsavailable_oneliners[k].updateMapPinsCache(this.local_map_pins);
  }
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  var k: int;
  wrappedMethod();

  for (k = 0; k < this.questsavailable_oneliners.Size(); k += 1) {
    this.questsavailable_oneliners[k].lookForCloserMapPin(thePlayer.GetWorldPosition());
  }
}

class TDMCQA_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCQA";

  private var visible_type: name;

  function prepare(
    icon: string,
    visible_type: name,
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCQA_Oneliner {
    this.visible_type = visible_type;
    this.setText("<img src='img://icons/markers/" + icon + "' height='28' width='28' />");
    this.offset = Vector(0, 0, 1.0);

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.type == this.visible_type;
  }
}
