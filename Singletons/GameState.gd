extends Node

var current_seed: int = 1
var raft_unlocked: bool = false
var current_biome: String = "lush"
var time_of_day: float = 8.0
var day_length_seconds: float = 600.0

var home_seed: int = 999999
var last_seed: int = 1
var at_home: bool = false

func reset_defaults() -> void:
    current_seed = 1
    last_seed = 1
    raft_unlocked = false
    current_biome = "lush"
    time_of_day = 8.0
    at_home = false

func to_dict() -> Dictionary:
    return {
        "current_seed": current_seed,
        "last_seed": last_seed,
        "raft_unlocked": raft_unlocked,
        "current_biome": current_biome,
        "time_of_day": time_of_day,
        "home_seed": home_seed,
        "at_home": at_home
    }

func from_dict(d: Dictionary) -> void:
    current_seed = d.get("current_seed", 1)
    last_seed = d.get("last_seed", 1)
    raft_unlocked = d.get("raft_unlocked", false)
    current_biome = d.get("current_biome", "lush")
    time_of_day = float(d.get("time_of_day", 8.0))
    home_seed = d.get("home_seed", 999999)
    at_home = d.get("at_home", false)
