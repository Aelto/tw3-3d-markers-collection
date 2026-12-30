@addField(TDMC_Cache)
var activequest_oneliners: TDMCAQ_Oneliners;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.activequest_oneliners = (new TDMCAQ_Oneliners in this)
    .prepare(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  wrappedMethod();
  this.activequest_oneliners.updateMapPinsCache(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  wrappedMethod();
  this.activequest_oneliners.updateToCurrentlyTrackedQuest();
}

////////////////////////////////////////////////////////////////////////////////
// wraps to react to quest updates

/// forces a refresh of the map pins & the oneliner after it so that it uses
/// the updated quest title, and most importantly the updated map pin location.
///
/// Without a forced refresh of the map pins, because it uses a cached list the
/// highlighted map pin is still the old one until the timer that refreshes the
/// cache runs.
function TMDCAQ_refreshPinsAndOneliner() {
	var local_map_pins: array<SCommonMapPinInstance>;

	local_map_pins = theGame
      .GetCommonMapManager()
      .GetMapPinInstances(theGame.GetWorld().GetPath());

  TDMC_CacheGet().activequest_oneliners.updateMapPinsCache(local_map_pins);
  TDMC_CacheGet().activequest_oneliners.updateToCurrentlyTrackedQuest();
}


@wrapMethod(CR4HudModuleQuests)
function OnHighlightNextObjective(action: SInputAction) {
  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();

  return wrappedMethod(action);
}

@wrapMethod(CR4HudModuleQuests)
function OnQuestTrackingStarted(journalQuest: CJournalQuest) {
  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();

  wrappedMethod(journalQuest);
}

@wrapMethod(CR4HudModuleQuests)
function OnTrackedQuestUpdated(journalQuest: CJournalQuest) {
  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();

  wrappedMethod(journalQuest);
}

@wrapMethod(CR4HudModuleQuests)
function OnTrackedQuestObjectivesUpdated(journalObjective: CJournalQuestObjective) {
  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();

  wrappedMethod(journalObjective);
}

@wrapMethod(CR4HudModuleQuests)
function OnTrackedQuestObjectiveHighlighted(journalObjective: CJournalQuestObjective, objectiveIndex: int) {
  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();

  wrappedMethod(journalObjective, objectiveIndex);
}

@wrapMethod(CR4HudModuleQuests)
function UpdateObjectives() {
  wrappedMethod();

  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();
}

@wrapMethod(CR4HudModuleQuests)
function HighlightObjective(objective: CJournalQuestObjective) {
  wrappedMethod(objective);

  if (!theGame.GetGuiManager().IsAnyMenu())
    TMDCAQ_refreshPinsAndOneliner();
}

////////////////////////////////////////////////////////////////////////////////

class TDMCAQ_Oneliners {
  var tracked_quest: CJournalQuest; 
  var oneliners: array<TDMCAQ_Oneliner>;
  var cached_map_pins: array<SCommonMapPinInstance>;

  function prepare(
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCAQ_Oneliners {
    this.updateMapPinsCache(local_map_pins);
    this.updateToCurrentlyTrackedQuest();

    return this;
  }

  public function updateMapPinsCache(
    out local_map_pins: array<SCommonMapPinInstance>
  ) {
    var k: int;

    this.cached_map_pins.Clear();
    for (k = 0; k < local_map_pins.Size(); k += 1) {
      if (this.shouldMapPinBeCached(local_map_pins[k])) {
        this.cached_map_pins.PushBack(local_map_pins[k]);
      }
    }
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return theGame.GetCommonMapManager().IsQuestPinType(pin.type);
  }

  public function updateToCurrentlyTrackedQuest() {
    var tracked_quest: CJournalQuest;
    var tracked_pins: array<SCommonMapPinInstance>;
    var k: int;

    tracked_quest = theGame.GetJournalManager()
      .GetTrackedQuest();

    for (k = 0; k < this.cached_map_pins.Size(); k += 1) {
      if (this.isTracked(this.cached_map_pins[k])) {
        tracked_pins.PushBack(this.cached_map_pins[k]);
      }
    }
    if (this.tracked_quest != tracked_quest || this.oneliners.Size() != tracked_pins.Size()) {
      this.tracked_quest = tracked_quest;

      for (k = 0; k < this.oneliners.Size(); k += 1) {
        this.oneliners[k].unregister();
      }
      this.oneliners.Clear();

      for (k = 0; k < tracked_pins.Size(); k += 1) {
        this.oneliners.PushBack((new TDMCAQ_Oneliner in this)
            .prepare(tracked_pins[k]));
      }
    } else {
      for (k = 0; k < tracked_pins.Size(); k += 1) {
        this.oneliners[k].setPin(tracked_pins[k]);
      }
    }
  }

  function isTracked(
    out pin: SCommonMapPinInstance
  ): bool {
    var objective: CJournalQuestObjective;
    var objective_quest: CJournalQuest;

    objective = (CJournalQuestObjective)theGame
      .GetJournalManager()
      .GetEntryByGuid(pin.guid);

    if (objective) {
      objective_quest = objective.GetParentQuest();

      return this.tracked_quest.guid == objective_quest.guid;
    }

    return false;
  }
}

class TDMCAQ_Oneliner extends TDMC_Oneliner {
  default tag = "TDMCAQ";

  function prepare(
    out pin: SCommonMapPinInstance
  ): TDMCAQ_Oneliner {
    this.updatePin(pin);
    this.register();

    return this;
  }

  function setPin(
    out pin: SCommonMapPinInstance
  ) {
    this.updatePin(pin);
    this.update();
  }

  private function updatePin(
    out pin: SCommonMapPinInstance
  ) {
    var objective: CJournalQuestObjective;

    objective = (CJournalQuestObjective)theGame
        .GetJournalManager()
        .GetEntryByGuid(pin.guid);

    this.setText(
        "<img src='img://icons/markers/"
        + (pin.isHighlighted ? "icon_quest_active.png" : "icon_quest_alternative.png")
        + "' height='32' width='32' /><br/>"
        + "<font size='16'>"
        + GetLocStringById(objective.GetTitleStringId())
        + "</font>"
    );
    this.position = pin.position;
  }
}
