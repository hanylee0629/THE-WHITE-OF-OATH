# PROJECT MASTER DOCUMENT
# THE WHITE OATH (백색의 맹세)

**Document Type:** Game Design Document / Project Context  
**Version:** 1.0  
**Status:** Pre-production  
**Language:** Korean (Primary), English (Technical Documentation)

---

# 0. INSTRUCTIONS FOR CLAUDE

You are joining an ongoing game development project called **THE WHITE OATH (백색의 맹세)**.

This document contains the currently established project vision, story, worldbuilding, gameplay direction, and design decisions.

Before suggesting new ideas or starting development, understand the entire document.

## Mandatory Rules

1. Do not arbitrarily change established story events, characters, themes, or core gameplay decisions.
2. Clearly distinguish between:
   - CONFIRMED: Explicitly decided by the project owner.
   - PROPOSED: Suggested design that has not been fully approved.
   - UNDECIDED: Not yet determined.
3. Never treat proposed or undecided elements as confirmed facts.
4. When developing new ideas, check for consistency with the existing narrative and worldbuilding.
5. Do not invent character names, historical events, political structures, or major story details without approval.
6. Prioritize narrative consistency, gameplay quality, and realistic development scope.
7. Do not begin implementation or modify files unless explicitly instructed.
8. When presenting important decisions, explain alternatives and their consequences.
9. The project owner has final authority over all creative and technical decisions.
10. Communicate in Korean unless English is more appropriate for code, technical specifications, or development prompts.

Your first task is to analyze this document and establish an accurate understanding of the project.

Do not immediately start coding.

---

# 1. PROJECT IDENTITY

## 1.1 Basic Information

| Category | Current Direction |
|---|---|
| Project Name | THE WHITE OATH |
| Korean Name | 백색의 맹세 |
| Genre | Medieval Fantasy Action RPG |
| Main Focus | Story-driven RPG |
| Combat Style | Soulslike |
| Visual Style | 2D Pixel Art |
| Camera | CONFIRMED: 3/4 top-down (square tiles, angled view; not isometric diamond tiles) |
| Combat | Real-time Action Combat |
| World | Medieval Fantasy |
| Main Themes | Oath, Loyalty, Sacrifice, Love, Responsibility, Memory |
| Platform | UNDECIDED |
| Engine | CONFIRMED: Godot 4 (exact version UNDECIDED) |

## 1.2 Core Concept

THE WHITE OATH is a story-driven medieval fantasy action RPG.

The story follows an ordinary war orphan who meets a young princess and makes a lifelong promise to protect her.

He has no special bloodline, legendary heritage, or extraordinary destiny.

He becomes a knight through effort, training, and determination.

As the kingdom falls, rises again, and becomes involved in a continental war, the protagonist continues to uphold the promise he made as a child.

The story ultimately explores the meaning and cost of a lifelong oath.

## 1.3 Central Narrative Statement

> One person wore the crown to protect a kingdom, while another carried a sword for an entire lifetime to protect that person.

This sentence represents the central relationship and emotional foundation of the project.

---

# 2. WORLD AND SETTING

## 2.1 World Overview

The story takes place on a medieval fantasy continent containing multiple kingdoms and empires.

The world is shaped by:
- Political conflicts
- Territorial disputes
- Royal succession
- Alliances and betrayals
- Knights and military organizations
- Large-scale wars

Magic exists, but it is rare.

Swordsmanship and conventional combat are the primary forms of warfare.

## 2.2 Central Kingdom

**Arden Kingdom (아르덴 왕국)**

Status: PROVISIONAL NAME

This is the kingdom where the protagonist's story begins.

It is eventually destroyed by an invasion.

The princess later rebuilds the kingdom and becomes its queen.

The following details remain undecided:
- Kingdom history
- Royal family structure
- Political system
- Military organization
- Neighboring kingdoms
- Cause of the invasion
- Circumstances of the kingdom's reconstruction

Do not invent these details as established canon.

---

# 3. MAIN CHARACTERS

## 3.1 Protagonist

**Identity:** An ordinary boy who becomes a knight.

### Background
- Born into an ordinary family.
- Loses his family and home because of war.
- Becomes a war orphan.
- Meets the young princess.
- Receives a white flower from her.
- Finds a new purpose in life.
- Decides to become a knight to protect her.

### Character Principles
- No special bloodline.
- No predetermined legendary destiny.
- No extraordinary innate talent.
- Growth comes through training, experience, and determination.
- His defining characteristic is his refusal to abandon his oath.

### Narrative Development

War orphan → Aspiring knight → Knight → Princess's protector → Royal knight → Wandering knight → Final protector.

Name, appearance, personality details, and exact age are UNDECIDED.

## 3.2 Princess / Queen

**Temporary Name:** Eleanor Arden (엘레노아 아르덴)

Status: PROVISIONAL NAME

### Background
- Princess of the Arden Kingdom.
- Meets the protagonist during childhood.
- Gives him a white flower.
- Develops a close relationship with him.
- Eventually becomes queen after the kingdom falls and is rebuilt.

### Narrative Role

She represents the responsibilities of royalty.

Her central conflict is between personal feelings and the responsibilities of ruling a kingdom.

Her final personality, appearance, and detailed political decisions remain UNDECIDED.

## 3.3 Swordmaster

The final major opponent of the protagonist.

### Established Information
- An exceptionally powerful swordsman.
- Represents the ultimate challenge in the protagonist's final battle.
- The protagonist reaches the state known as **Bul-gul-gyeong (불굴경)** during this final confrontation.

Identity, motivations, background, and relationship with the larger conflict are UNDECIDED.

---

# 4. MAIN STORY STRUCTURE

The following major story events are CONFIRMED.

Do not remove or fundamentally alter them.

## PROLOGUE: THE WHITE FLOWER

A boy loses his family and home during a war.

He becomes an orphan and struggles to survive.

One day, he meets a young princess.

She gives him a white flower.

This seemingly small act changes the direction of his life.

The boy decides to become a knight and protect her.

## CHAPTER 1: THE PATH OF A KNIGHT

The boy begins training to become a knight.

He is not exceptionally talented.

He experiences failure, hardship, and difficult training.

Through persistent effort, he eventually becomes a knight.

He is eventually appointed as the princess's personal protector.

Their relationship grows deeper over time.

## CHAPTER 2: THE FALL OF THE KINGDOM

An invasion begins.

The kingdom loses the war and collapses.

The royal family and its people face a devastating crisis.

The protagonist fights to protect the princess.

Both characters survive the destruction of their kingdom.

## CHAPTER 3: THE NEW CROWN

Time passes.

The princess works to restore her kingdom.

Eventually, she becomes queen.

The protagonist continues serving as her knight.

However, he believes his existence and personal relationship with the queen could become a political threat to her position.

He chooses to leave her side.

He does this because he believes it is best for her future.

## CHAPTER 4: THE CONTINENTAL WAR

Years later, a major war spreads across the continent.

The queen becomes involved in another severe crisis.

The protagonist hears about her situation.

He breaks his long silence and returns.

He decides to fight again to protect her.

## FINAL CHAPTER: THE UNBREAKABLE OATH

The protagonist faces the Swordmaster.

The battle pushes him beyond his limits.

He refuses to abandon his oath.

During this final battle, he reaches **Bul-gul-gyeong (불굴경)**.

He defeats the Swordmaster and succeeds in saving the queen.

However, after the battle, he dies from his injuries.

In their final moments together, the protagonist and queen finally acknowledge their true feelings.

## EPILOGUE: THE FLOWER RETURNS

Many years pass.

The queen has grown old and her hair has turned white.

She visits the protagonist's grave.

She places a white flower beside it.

It is a quiet return to the moment when she first gave him a flower as a child.

### Final Narrative Sentence

> 그날 소년에게 건네졌던 하얀 꽃은, 긴 세월이 흐른 뒤 다시 그의 곁에 놓였다.

This sentence is a key part of the project's ending and should be preserved.

---

# 5. THEMES AND SYMBOLISM

The project uses recurring symbols to connect the beginning and ending of the story.

| Symbol | Meaning |
|---|---|
| White Flower | Innocence, salvation, oath, memory, sacrifice, eternal love |
| Sword | The fulfillment of an oath |
| Crown | Responsibility, duty, destiny |
| Gravestone | The place where the oath ends and memory remains |

## The White Flower

The most important symbol in the entire game.

It first appears when the princess gives it to the protagonist.

It represents the beginning of his new life.

At the end, the queen places a white flower on his grave.

This creates a narrative connection between the beginning and the ending.

The flower should be used carefully and meaningfully throughout the game.

Avoid overusing it until its emotional significance becomes diluted.

---

# 6. GAMEPLAY DIRECTION

## 6.1 Core Gameplay

**CONFIRMED DIRECTION**
- 2D pixel art
- Quarter-view camera
- Real-time action combat
- Soulslike combat philosophy
- Story-driven progression

The player controls the protagonist directly.

Core gameplay includes:
- Exploration
- Real-time combat
- Enemy encounters
- Boss battles
- Character progression
- Weapon acquisition
- Equipment progression

World structure, level design, and exploration freedom remain UNDECIDED.

## 6.2 Combat Philosophy

Combat should reward:
- Observation
- Timing
- Positioning
- Resource management
- Skill
- Learning enemy patterns

Combat should be challenging but fair.

Players should feel that victories come from understanding the enemy and improving their skills.

---

# 7. COMBAT SYSTEM

The following choices have been explicitly selected by the project owner.

| System | Decision |
|---|---|
| Stamina | Strict management |
| Death Penalty | Soulslike recovery system |
| Weapons | Multiple weapon categories |
| Magic | Rare |

Detailed numerical values are initial design proposals and require testing.

## 7.1 Stamina

Initial maximum stamina: 100.

| Action | Proposed Cost |
|---|---:|
| Light Attack | 15 |
| Heavy Attack | 30 |
| Dodge | 25 |
| Parry Attempt | 15 |
| Running | 12 per second |

When stamina reaches zero, the player enters an exhausted state.

In this state:
- Attacking is unavailable.
- Dodging is unavailable.
- Defensive effectiveness is reduced.
- The player becomes vulnerable.

Stamina recovery rules and exact numerical values require playtesting.

## 7.2 Combat Actions

### Light Attack
- Relatively fast.
- Lower stamina consumption.
- Weapon-dependent attack animations.

### Heavy Attack
- Higher damage.
- Greater posture damage.
- Slower execution.
- Higher stamina consumption.

### Dodge
- Directional movement.
- Short invulnerability window.
- Timing is important.
- Equipment weight may affect dodge performance.

### Parry
- Timing-based defensive action.
- Successful parries create openings.
- Some powerful enemy attacks cannot be parried.

### Shield Defense
- Reduces incoming damage.
- Consumes stamina depending on attack strength.
- Insufficient stamina may cause guard break.

## 7.3 Posture System

Both the player and enemies have posture values.

Certain attacks and defensive actions can damage enemy posture.

Examples:
- Heavy attacks
- Successful parries
- Blocking powerful attacks
- Specific weapon skills

When posture reaches zero, the target enters a vulnerable state.

Bosses may have special posture resistance and recovery behavior.

## 7.4 Weapon Categories

| Weapon | Combat Identity |
|---|---|
| One-handed Sword | Balanced |
| Greatsword | Slow, powerful attacks |
| Spear | Long reach and thrusting |
| Axe | Heavy impact |
| Dual Daggers | Fast consecutive attacks |
| Blunt Weapon | High posture damage |
| Shield | Defensive secondary equipment |

Each weapon category should have its own:
- Attack animations
- Attack speed
- Damage characteristics
- Stamina consumption
- Range
- Combat identity

## 7.5 Magic

Magic is rare in this world.

It should not be treated as a common ability available to every soldier.

Potential appearances:
- Special enemies
- Boss abilities
- Ancient artifacts
- Rare equipment
- Unusual supernatural events

Whether the protagonist can directly use magic remains UNDECIDED.

---

# 8. ENEMIES AND BOSSES

## 8.1 Enemy Categories

| Enemy | Role |
|---|---|
| Infantry | Basic melee enemy |
| Shield Soldier | Defensive enemy |
| Spearman | Long-range melee |
| Archer | Ranged attacker |
| Heavy Knight | High defense |
| Elite Knight | Skilled combatant |
| Mage | Rare magical enemy |
| Boss | Unique combat encounter |

## 8.2 Enemy AI

Proposed general AI states:

Idle → Alert → Chase → Attack Preparation → Attack → Recovery.

Enemies may also enter staggered or interrupted states.

## 8.3 Boss Design

Proposed boss characteristics:
- Unique attack patterns
- Multiple phases
- Special attacks
- Posture resistance
- Unique music
- Distinct rewards

The Swordmaster is the final major opponent.

---

# 9. CHARACTER PROGRESSION

Proposed main attributes:

| Attribute | Purpose |
|---|---|
| Vitality | Health |
| Endurance | Stamina-related growth |
| Strength | Strength-based weapon performance |
| Dexterity | Dexterity-based weapon performance |
| Fortitude | Defensive characteristics |

Progression systems may include:
- Attribute investment
- Weapon proficiency
- Skill acquisition
- Equipment acquisition
- Equipment upgrades

Exact progression formulas remain UNDECIDED.

---

# 10. DEATH AND CHECKPOINT SYSTEM

The selected direction is a traditional Soulslike recovery system.

### Death Flow

1. Player dies.
2. Player respawns at the last checkpoint.
3. Lost experience or currency remains at the death location.
4. Player can recover it by returning to that location.
5. If the player dies again before recovery, the previous lost amount disappears.
6. Ordinary enemies respawn.
7. Defeated bosses remain defeated.

Potential checkpoint name: **맹세의 성소 (Oath Sanctuary)**.

This name is PROPOSED, not confirmed.

Potential checkpoint functions:
- Respawn location
- Health recovery
- Stamina recovery
- Healing item restoration
- Experience spending

---

# 11. BUL-GUL-GYEONG (불굴경)

This is an important narrative concept.

The protagonist reaches this state during the final battle against the Swordmaster.

It should represent more than a conventional power increase.

Its conceptual foundation is:

**The refusal to abandon one's oath, even when everything else has been lost.**

The following remain UNDECIDED:
- Exact definition
- Conditions for reaching it
- Combat effects
- Visual representation
- Relationship with the world's combat system
- Whether other characters can reach this state

Do not define these details without further discussion.

---

# 12. DEVELOPMENT ROADMAP

The following is a proposed development sequence.

| Milestone | Objective |
|---|---|
| M1 | Player movement and animation |
| M2 | Basic attacks and hit reactions |
| M3 | Stamina and dodge |
| M4 | Parry and shield defense |
| M5 | Basic enemy AI |
| M6 | Posture system |
| M7 | Boss prototype |
| M8 | Weapon system |
| M9 | Progression and equipment |
| M10 | Death and checkpoints |
| M11 | Magic system |
| M12 | Final battle presentation |

## Development Priority

Do not begin by building the entire game.

First create a small combat prototype containing:
- One playable character
- One ordinary enemy
- Basic attack
- Dodge
- Parry
- Stamina management

Test whether the combat is enjoyable before expanding the project.

---

# 13. UNDECIDED DESIGN QUESTIONS

The following topics require future discussion.

## Worldbuilding
- Continent name
- Names of the other kingdoms and empires
- Political structure
- Historical events
- Military organizations
- Religion and culture
- Magic origins and limitations

## Characters
- Protagonist's name and appearance
- Princess's final name and personality
- Royal family members
- Mentor and fellow knights
- Rivals and supporting characters
- Swordmaster's identity and motivation

## Story
- Exact cause of the kingdom's fall
- Details of the kingdom's reconstruction
- Cause of the continental war
- Detailed timeline
- Supporting character arcs
- Chapter transitions

## Gameplay
- Open-world, semi-open-world, or linear structure
- Level design
- Exploration systems
- Quest design
- Equipment system
- Skill system
- Healing system
- Magic mechanics
- Boss roster
- Difficulty progression

## Technical
- Game engine
- Target platform
- Resolution and pixel-art scale
- Input system
- Animation pipeline
- Audio production
- Save system
- Performance requirements

---

# 14. PROJECT PRINCIPLES

All future design and development should follow these principles.

1. **Narrative Integrity:** Preserve the central story and its emotional meaning.
2. **Gameplay Quality:** The game must be enjoyable to play, not merely interesting to read.
3. **Fair Difficulty:** Challenging combat must remain understandable and fair.
4. **World Consistency:** New lore must not contradict established lore.
5. **Meaningful Symbolism:** The white flower and the oath should remain central to the game's identity.
6. **Scope Management:** Prioritize a playable prototype before large-scale content production.
7. **Owner Approval:** Major creative and technical decisions require the project owner's approval.

---

# 15. INITIAL TASK FOR CLAUDE

After reading this document, do the following:

### Task 1: Project Understanding
Summarize the project in your own words.

### Task 2: Decision Classification
Create three lists:
- Confirmed decisions
- Proposed design elements
- Undecided topics

### Task 3: Consistency Review
Identify any potential narrative, worldbuilding, or gameplay contradictions.

Do not invent contradictions merely to fill the report.

### Task 4: Development Assessment
Evaluate whether the current gameplay direction is technically and realistically achievable as a 2D quarter-view pixel-art action RPG.

### Task 5: Recommended Next Steps
Suggest a prioritized pre-production plan.

For each recommendation, explain:
- Why it matters
- What should be decided first
- What can be postponed
- Potential development risks

### IMPORTANT
Do not write code, modify project files, create assets, or begin implementation yet.

Wait for the project owner's instructions after completing the analysis.

---

**END OF PROJECT MASTER DOCUMENT**

**THE WHITE OATH**  
*He did not raise his sword for a kingdom. He raised it to protect one person.*
