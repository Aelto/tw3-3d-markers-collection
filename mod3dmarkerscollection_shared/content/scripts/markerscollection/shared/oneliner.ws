class TDMC_Oneliner extends SU_Oneliner {
  private var distance_display_oneliner: TDMC_OnelinerDistanceDisplay;

  /// Y offset that is given to the distance display oneliner in pixels.
  private var distance_display_y_offset: float;
  default distance_display_y_offset = 8.0f;

  function init(position: Vector, text: string): TDMC_Oneliner {
    this.position = position;
    this.setText(text);

    return this;
  }

  function register() {
    super.register();

    this.distance_display_oneliner = TDMC_CacheGet()
      .getDistanceDisplayOneliner();
  }

  public var was_visible_by_senses: bool;
  function getVisible(player_position: Vector): bool {
    var offset_from_center: float;

    if (!super.getVisible(player_position)) {
      this.was_visible_by_senses = false;
      return false;
    }

    offset_from_center = AbsF(0.5 - this.cached_screen_position.X);
    if (theGame.IsFocusModeActive()) {
      this.was_visible_by_senses = true;
      this.setOpacity(1);

      if (
        offset_from_center < 0.15
        && offset_from_center < this.distance_display_oneliner.current_offset
      ) {
        this.distance_display_oneliner
          .followOneliner(this, offset_from_center, this.distance_display_y_offset);
      }

      return true;
    }

    // the opacity is lowered as the OL drifts away from the center of the screen
    this.setOpacity(1 - offset_from_center * 3);
    this.was_visible_by_senses = this.opacity > 0;

    if (this.was_visible_by_senses) {
      if (
        offset_from_center < 0.15
        && offset_from_center < this.distance_display_oneliner.current_offset
      ) {
        this.distance_display_oneliner
          .followOneliner(this, offset_from_center, this.distance_display_y_offset);
      }
    }

    return this.was_visible_by_senses;
  }
}

/// A oneliner whose job is to display the distance from the player to another
/// oneliner.
class TDMC_OnelinerDistanceDisplay extends TDMC_Oneliner {
  public var current_offset: float;
  default current_offset = 1.0;

  private var y_offset: float;
  private var followed_oneliner: TDMC_Oneliner;
  public function followOneliner(other: TDMC_Oneliner, x_offset: float, y_offset: float) {
    this.followed_oneliner = other;
    this.current_offset = x_offset;
    this.y_offset = y_offset;
    this.register();
  }

  function getVisible(player_position: Vector): bool {
    if (
      this.followed_oneliner
      && this.followed_oneliner.getVisible(player_position)
    ) {
      this.current_offset = 1.0;
      this.position = this.followed_oneliner.getPosition();
      this.setOpacity(this.followed_oneliner.opacity);

      this.text = "<font size='16'>" +
        FloorF(VecDistance2D(player_position, this.position)) + "m"
        + "</font>";


      this.update();
      return true;
    }

    return false;
  }

  function getScreenPosition(
    hud: CR4ScriptedHud,
    out screen_position: Vector
  ): bool {
    var result: bool = super.getScreenPosition(hud, screen_position);

    // only increase the Y position if result is `true`, or `1` when cast to an
    // integer.
    screen_position.Y += this.y_offset * (int)result;

    return result;
  }
}

class TDMC_OnelinerWithCache extends TDMC_Oneliner {
  protected var cached_map_pins: array<SCommonMapPinInstance>;

  public function updateMapPinsCache(
    // out parameter to avoid copying the array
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
    return true;
  }
}

/// Sub-type of TDMC_Oneliner that is supposed to be unique based on a list of
/// map-pins it contains.
class TDMC_OnelinerUnique extends TDMC_OnelinerWithCache {
  /// Maximum distance for displayed map pins
  protected var maximum_distance: float;
  default maximum_distance = 150.0f;

  private var cached_distance_to_player: float;

  public function updateMapPinsCache(
    // out parameter to avoid copying the array
    out local_map_pins: array<SCommonMapPinInstance>
  ) {
    var empty: Vector;
    super.updateMapPinsCache(local_map_pins);
    if (this.cached_map_pins.Size() == 0) {
      this.position = empty;
      this.unregister();
    }
  }

  public function lookForCloserMapPin(player_position: Vector) {
    var k: int;

    this.computeSelfDistance(player_position);
    for (k = 0; k < this.cached_map_pins.Size(); k += 1) {
      this.setPositionIfCloser(player_position, this.cached_map_pins[k]);
    }
  }

  protected function computeSelfDistance(player_position: Vector) {
    this.cached_distance_to_player = VecDistanceSquared2D(
      player_position,
      this.position
    );

    if (
      this.maximum_distance > 0
      && cached_distance_to_player > this.maximum_distance * this.maximum_distance
    ) {
      this.unregister();
    }
  }

  protected function setPositionIfCloser(
    player_position: Vector,
    out other: SCommonMapPinInstance
  ) {
    var distance: float;

    distance = VecDistanceSquared2D(
      player_position,
      other.position
    );

    if (
      this.maximum_distance > 0
      && distance > this.maximum_distance * this.maximum_distance
    ) {
      return;
    }

    if (distance < this.cached_distance_to_player) {
      this.cached_distance_to_player = distance;
      this.position = other.position;
      this.register();
    }
  }
}
