-- MANA (stella G, potere): gli attacchi diventano piu' forti come sempre. In piu' la boccetta blu ti
-- galleggia sopra la testa e si riempie da sola ("GLU GLU GLU") con la barra del mana che sale... e sale
-- troppo: "TROPPO PIENO!". La boccetta trema, il tappo salta via e atterra ai piedi del nemico (cerchio
-- azzurro: l'avviso). Da li' esplode un geyser di mana che lo spara in alto tra scintille di rune.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 120, 255)
	local CYAN = Color3.fromRGB(90, 230, 255)
	local CORK = Color3.fromRGB(170, 120, 70)

	local function overflow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or BLUE
		local c2 = item.colors[2] or CYAN
		local fxc = G.fxColor(item.fx, c2)
		local bottle = S.model(item, { height = 2.4 })
		local cork = S.part({ size = Vector3.new(0.6, 0.5, 0.6), color = CORK, mat = "Wood", life = 2.6 })
		local shaking, corked = 0, true
		S.show("meter", u, { tx = "MANA", c = c2, dur = 1.1 })
		S.say(u.model, "GLU GLU GLU", c2, 0.9)
		S.loop(function(dt, t)
			if not (bottle.Parent and u.alive and u.root) then
				if bottle.Parent then
					S.remove(bottle)
				end
				return false
			end
			local wob = math.sin(t * 40) * 0.25 * shaking
			local cf = CFrame.new(u.root.Position + UP * (5 + math.sin(t * 3) * 0.3)) * CFrame.Angles(wob, t * 1.5, wob * 0.5)
			S.place(bottle, cf)
			if corked and cork.Parent then
				cork.CFrame = cf * CFrame.new(0, 2.5, 0)
			end
			return t < 2.4
		end, 2.6)
		local at
		S.seq({
			{ 1.0, function()
				if not (u.alive and bottle.Parent) then
					return
				end
				shaking = 1
				S.say(bottle, "TROPPO PIENO!", c, 0.7)
				S.show("glyphs", bottle, { tx = "!!", c = c2, n = 4, mode = "burst" })
			end },
			{ 1.3, function()
				if not (u.alive and bottle.Parent) then
					return
				end
				local e = S.enemy(u, 60)
				at = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
				corked = false
				S.show("label", bottle.PrimaryPart and bottle.PrimaryPart.Position + UP * 3 or at, { tx = "POP!", c = CORK, size = 0.9 })
				S.fly(cork, cork.Position, at + UP * 0.3, 0.5, 6, nil, 3)
				S.warn(at, 4.5, 0.8, fxc)
			end },
			{ 2.1, function()
				if not (u.alive and at) then
					return
				end
				S.fx("geyser", { c = c, pos = at, r = 4 })
				S.show("spot", at, { c = c2, r = 4, dur = 0.7 })
				S.show("glyphs", at + UP * 2, { tx = "*+o", c = c2, n = 10, mode = "rise", dur = 1 })
				S.show("label", at + UP * 8, { tx = "OVERFLOW!", c = c2, size = 1.2 })
				S.hit(u, at, 4.5, 10 * k, { knock = 10, up = 40, fx = item.fx, bag = bag })
				S.remove(cork)
			end },
			{ 2.4, function()
				if bottle.Parent then
					S.fade(bottle, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			overflow(ps, item)
		end,
	}
end
