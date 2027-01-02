-- AFK (stella D, potere): sparisci e ti riposi come sempre, ma con stile: sopra la testa compare "AFK"
-- e un anello di pallini che gira come un caricamento infinito. Sembri un bersaglio facile, invece
-- chi ti colpisce rimbalza (i colpi tornano indietro, "LAG!"). Dopo un po' la rotella si ferma, un
-- cerchio si allarga attorno a te (avviso) e torni gridando "SCUSATE, ERO A CENA!": l'onda spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(170, 175, 185)
	local DOT = Color3.fromRGB(120, 200, 255)

	local function away(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or GREY
		local dc = G.fxColor(item.fx, DOT)
		S.say(u.model, "AFK", c, 3.6)
		S.show("glyphs", u, { tx = "z", c = c, n = 4, mode = "rise" })
		-- la rotella del caricamento
		local dots = {}
		for i = 1, 8 do
			dots[i] = S.part({ size = Vector3.new(0.4, 0.4, 0.4), shape = "Ball", color = dc, neon = true, life = 4.4 })
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 4 then
				for i = 1, 8 do
					S.remove(dots[i])
				end
				return false
			end
			local head = u.root.Position + UP * 4.2
			for i = 1, 8 do
				local ang = i * math.pi / 4 - t * 6
				dots[i].CFrame = CFrame.new(head + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.3)
				dots[i].Transparency = ((i + math.floor(t * 8)) % 8) / 9
			end
			return true
		end, 5)
		-- i colpi rimbalzano su di te
		local guard = { t = G.now() + 3.8, hp = 30, mode = "reflect", onBreak = function()
			if u.alive then
				S.show("label", u, { tx = "LAG!", c = dc })
			end
		end }
		if not (u.shield and u.shield.t > G.now()) then
			u.shield = guard
		end
		S.seq({
			{ 3.3, function()
				if u.alive and u.root then
					local p = S.ground(G.pos(u))
					S.warn(p, 15, 0.7, dc)
					S.show("ring", p, { c = dc, r = 15, n = 2 })
				end
			end },
			{ 4.0, function()
				if u.shield == guard then
					u.shield = nil
				end
				if not (u.alive and u.root) then
					return
				end
				local p = G.pos(u)
				S.say(u.model, "SCUSATE, ERO A CENA!", Color3.fromRGB(255, 220, 120), 1.6)
				S.fx("nova", { pos = p, r = 15, c = dc })
				S.show("props", p + UP * 2, { c = Color3.fromRGB(240, 240, 240), n = 4, mode = "cube" })
				local n, list = S.hit(u, p, 15, 8 * k, { knock = 70, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("label", list[i].u, { tx = "BENTORNATO?!", c = c, size = 0.7 })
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
			away(ps, item)
		end,
	}
end
