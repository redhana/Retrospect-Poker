class_name Rules
extends RefCounted
## The shared "How to Play" rulebook, used by both the title screen and the in-game pause menu.
##
## It is written on the parchment (res://ui/map.png), so all text is dark ink.
## make_panel() hands back a full-screen Control with the scroll, a scrollable rulebook and a
## Back button. Add it under a CanvasLayer; call it again only after the previous one is freed.

const FONT_PATH := "res://ui/PatrickHand-Regular.ttf"   ## readable body font for the wall of text

const TEXT := """[center][font_size=34][color=#8a3a15]HOW TO PLAY[/color][/font_size]
[color=#5a3a17][font_size=20]a game against time[/font_size][/color][/center]


[font_size=22][color=#8a3a15]THE MATCH[/color][/font_size]
You sit down with two bots at a poker table. One [color=#5a3a17]game[/color] lasts [color=#5a3a17]10 rounds[/color]. Whoever holds the most chips when the last round ends wins that game. Games never run out — when one finishes you can deal another, for as long as you like.

• Three players: [color=#5a3a17]You[/color] (nearest the camera), Bot Left and Bot Right.
• Everyone starts with the same stack. You pick it on the title screen (500 by default, 100–5000).
• Every round begins by everyone paying the [color=#5a3a17]opening bet[/color] (the ante) into the pot — 10 by default, 5–100.
• The smallest legal bet or raise is [color=#5a3a17]double the opening bet[/color].
• A player with no chips is [color=#5a3a17]out[/color]: they sit the round out and only watch.
• The game ends early if just one player still has chips.

[font_size=22][color=#8a3a15]A ROUND OF TEXAS HOLD'EM[/color][/font_size]
You get two private cards, and five shared cards are revealed in the middle. Your hand is the best five cards you can make from your two plus the five shared cards.

• [color=#5a3a17]Pre-flop[/color] — two hole cards each, then a betting round.
• [color=#5a3a17]Flop[/color] — three shared cards, then a betting round.
• [color=#5a3a17]Turn[/color] — a fourth shared card, then a betting round.
• [color=#5a3a17]River[/color] — a fifth shared card, then the last betting round.
• [color=#5a3a17]Showdown[/color] — everyone still in turns their cards over; the best hand takes the pot.

[font_size=22][color=#8a3a15]ON YOUR TURN[/color][/font_size]
• [b]1[/b] Fold  ·  [b]2[/b] Check / Call  ·  [b]3[/b] Bet / Raise — or just click the buttons.
• Drag the slider (or press the arrow keys) to set the amount; take it to the top to go [color=#5a3a17]all-in[/color].
• A betting round ends once everyone still in has matched the highest bet.
• Only [color=#5a3a17]three raises[/color] are allowed per betting round — after that you may only call or fold.
• Short of chips? You pay what you have and go all-in. A stack never drops below zero.

[font_size=22][color=#8a3a15]HAND RANKINGS[/color][/font_size]
Best to worst:
1. Straight flush  (a royal flush is the very best)
2. Four of a kind
3. Full house
4. Flush
5. Straight
6. Three of a kind
7. Two pair
8. Pair
9. High card

An ace may also play low: A-2-3-4-5 counts as a straight.

[font_size=22][color=#8a3a15]TIME JUMP — THE TWIST[/color][/font_size]
The bar in the bottom-right corner fills by one every round. [color=#5a3a17]Three rounds become one jump[/color], and you can bank up to [color=#5a3a17]three jumps[/color].

On your turn, if you have a jump saved, the glowing "[color=#b0700f]N jumps[/color]" button becomes clickable:
• Click it, then click one of your two cards — that is the card you send back in time.
• The world turns black and white. Flick through past rounds with the arrow keys (or the ‹ › buttons).
• Pick one of your earlier cards to pull forward. The card in your hand becomes it, giving you a stronger hand right now.
• You cannot pull back a card you can already see, nor one that was lying on the shared board that round.
• If you had folded that round, taking a card means you [color=#5a3a17]un-fold[/color]: you pay what you would have owed to have stayed in.

[font_size=22][color=#8a3a15]WHAT A JUMP ACTUALLY DOES[/color][/font_size]
Two things happen at once, and this is the heart of the game:
• In the [color=#5a3a17]present[/color], the card in your hand is swapped for the card from the past. [color=#5a3a17]This lasts only until the end of the round[/color] — afterwards it changes back.
• In the [color=#5a3a17]past[/color], the round you reached into is replayed with your old card: it is re-scored and the money is paid out again. Yours — and the other players' — chip counts change as that history is rewritten.

So a jump is BOTH a better hand now AND a rewritten payout then.

[font_size=22][color=#8a3a15]THE BOTS JUMP TOO[/color][/font_size]
Every third round the bots can also reach into the past, and they always choose the swap that earns them the most. When one jumps, the screen flashes black and white. They spend none of your jumps.

[font_size=22][color=#8a3a15]EDGE CASES WORTH KNOWING[/color][/font_size]
• You can only jump on your own turn, only while you are still in the hand, and only after at least one round has been recorded.
• Three rounds earn one jump; you can hold at most three. Filling the bar past that wastes the extra rounds.
• A jump can be cancelled for free — press Back to the present (or Esc) and the jump is not spent.
• Split pots are shared equally; the odd leftover chip goes to the lowest-seated winner.
• The bots fold, call and bluff by simple rules — fair, but far from perfect.
• Press [b]Esc[/b] at any time during a game to open this menu (Resume / How to Play / Quit to Title / Quit Game).

[center][color=#6f5f47]Good luck — and mind the timeline.[/color][/center]"""


## Full-screen Control: the parchment with the rulebook on it and a Back button.
## `on_back` is called when Back is pressed.
static func make_panel(on_back: Callable) -> Control:
	var root := Control.new()
	root.name = "RulesPanel"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Keep the current menu visible behind the rulebook; dim it gently rather than covering it.
	shade.color = Color(0.05, 0.04, 0.04, 0.30)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	# Keep the complete 16:9 map inside the viewport; rule text stays within its paper area.
	var panel := Control.new()
	panel.custom_minimum_size = Vector2(1100, 619)
	center.add_child(panel)
	panel.add_child(UIStyle.parchment_background())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 270)
	margin.add_theme_constant_override("margin_right", 230)
	margin.add_theme_constant_override("margin_top", 100)
	margin.add_theme_constant_override("margin_bottom", 65)
	panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(col)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(590, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.text = TEXT
	body.custom_minimum_size = Vector2(570, 0)
	body.add_theme_font_size_override("normal_font_size", 14)
	body.add_theme_font_size_override("bold_font_size", 14)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_color_override("default_color", UIStyle.PARCH_INK)
	var body_font := _body_font()
	if body_font:
		for key in ["normal_font", "bold_font", "italics_font", "bold_italics_font"]:
			body.add_theme_font_override(key, body_font)
	scroll.add_child(body)

	var back := UIStyle.menu_button("Back", 30, UIStyle.PARCH_INK, UIStyle.PARCH_INK_HOVER,
		UIStyle.PARCH_ORNAMENT, false)
	back.pressed.connect(func(): on_back.call())
	col.add_child(back.get_parent())

	return root


static func _body_font() -> Font:
	if ResourceLoader.exists(FONT_PATH):
		return load(FONT_PATH)
	return null
