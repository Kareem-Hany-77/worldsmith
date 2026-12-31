from worldsmith.core.rng import WorldRNG
from worldsmith.models.civilization import Civilization
from worldsmith.models.war import War
from worldsmith.services.border_contacts import first_contacts

WAR_CHANCE = 0.75
SECOND_WAR_CHANCE = 0.4
STALEMATE_CHANCE = 0.12
NAME_FORMS = ["The {a}-{d} War", "The War of {t}", "The {t} Campaign", "The Siege of {t}"]


def _alive(civ: Civilization, realm_id: int, year: int) -> bool:
    return civ.realms[realm_id].power_at(year) > 0


def plan_wars(civ: Civilization, rng: WorldRNG, end_year: int) -> list:
    """Neighbours that touch may go to war. Each pair is decided on its own
    random stream, so changing one war never changes another."""
    wars = []
    contacts = first_contacts(civ, end_year)
    for (a, b), contact in sorted(contacts.items()):
        pair_rng = rng.child(f"war-{a}-{b}")
        if pair_rng.random() > WAR_CHANCE:
            continue
        year = contact + pair_rng.randint(5, 60)
        for n in range(2):
            war = _make_war(civ, pair_rng, a, b, year, end_year)
            if war is None:
                break
            wars.append(war)
            if n == 0 and pair_rng.random() > SECOND_WAR_CHANCE:
                break
            year = war.end + pair_rng.randint(40, 120)
    seen = {}
    for w in sorted(wars, key=lambda w: w.start):
        seen[w.name] = seen.get(w.name, 0) + 1
        if seen[w.name] > 1:
            w.name += " II" if seen[w.name] == 2 else f" {seen[w.name]}"
    wars.sort(key=lambda w: (w.start, w.attacker, w.defender))
    return wars


def _make_war(civ, rng, a, b, start, end_year):
    if start >= end_year or not (_alive(civ, a, start) and _alive(civ, b, start)):
        return None
    attacker, defender = (a, b) if rng.random() < 0.5 else (b, a)
    end = min(end_year, start + rng.randint(3, 14))
    pa = civ.realms[attacker].power_at(start)
    pd = civ.realms[defender].power_at(start)
    winner = None
    if rng.random() >= STALEMATE_CHANCE:
        winner = attacker if rng.random() < pa / (pa + pd) else defender
    return War(_name(civ, rng, attacker, defender), attacker, defender, start, end, winner)


def _name(civ, rng, attacker, defender) -> str:
    towns = civ.realms[defender].towns
    place = rng.choice(towns).name if towns else civ.realms[defender].name
    form = rng.choice(NAME_FORMS)
    return form.format(a=civ.realms[attacker].name, d=civ.realms[defender].name, t=place)
