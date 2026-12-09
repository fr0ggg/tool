-- CARISMA (stella D, forza): al posto della calamita normale fai l'occhiolino. Dai denti parte una
-- scintilla dorata "TING!" e i nemici vicini restano a bocca aperta, con i cuoricini sopra la testa,
-- e ti vengono dietro come fan. Fra te e loro si allarga un cerchio rosa: una pozza di lucidalabbra.
-- Tu fai un passetto indietro con stile ("CON STILE, PREGO!") e i fan ci scivolano dentro: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 80, 190)
	local GOLD = Color3.fromRGB(255, 215, 80)

	local function wink(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local list = S.targets(u.team, G.pos(u), 18)
		local fans = {}
		for i = 1, #list do
			if #fans < 4 then
				fans[#fans + 1] = list[i].u
			end
		end
		if #fans == 0 then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local dir = S.dir(u, ps.aim)
		-- la stellina sui denti: si gonfia, gira e sparisce
		local star = S.part({ size = Vector3.new(0.4, 0.4, 0.15), color = GOLD, neon = true, life = 1 })
		S.anim(0.8, function(a)
			if star.Parent and u.root then
				local p = u.root.Position + UP * 2.1 + dir * 0.9
				local s = 0.3 + math.sin(a * math.pi) * 1.5
				star.Size = Vector3.new(s, s, 0.15)
				star.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, a * 8)
			end
		end)
		S.show("label", u.root.Position + UP * 4, { tx = "TING!", c = GOLD })
		S.show("sparkle", u.root.Position + UP * 2, { c = GOLD, n = 10, r = 2 })
		-- la pozza si mette davanti al primo fan (lo aspetta li'), mira bloccata subito
		local first = G.pos(fans[1])
		local pool = S.ground(first + G.flatDir(first, G.pos(u)) * 2.5)
		S.warn(pool, 5, 1.4, c)
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = c, transp = 0.25, mat = "Glass", life = 3 })
		S.anim(1.2, function(a)
			local r = 10 * S.ease.out(a)
			puddle.Size = Vector3.new(0.2, r, r)
			puddle.CFrame = CFrame.new(pool + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
		end)
		for i = 1, #fans do
			local t = fans[i]
			S.status(t, "charm", 1.6, 1, u)
			S.show("glyphs", t, { tx = "♥", c = c, n = 6, mode = "rise" })
			S.say(t.model or G.pos(t), (i % 2 == 1) and "WOW..." or "CHE STILE!", c, 1.2)
		end
		-- i fan camminano incantati verso la pozza
		S.anim(1.4, function(a, dt)
			for i = 1, #fans do
				local t = fans[i]
				if t.alive then
					local d = Vector3.new(pool.X - G.pos(t).X, 0, pool.Z - G.pos(t).Z)
					if d.Magnitude > 0.5 then
						G.pull(t, d.Unit * math.min(d.Magnitude, 9 * dt))
					end
				end
			end
		end)
		S.seq({
			{ 1.0, function()
				if u.alive then
					S.say(u.model, "CON STILE, PREGO!", GOLD, 0.9)
					G.knock(u, -dir * 28 + UP * 8)
				end
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.hit(u, pool, 5, 9 * k, { knock = 15, up = 30, fx = item.fx, slow = 1.5, bag = w })
				S.show("label", pool + UP * 3, { tx = "SPLASH!", c = c, size = 1.3 })
				S.show("props", pool, { mode = "ball", c = c, c2 = Color3.new(1, 1, 1), n = 12, r = 6, size = 0.5 })
				S.fade(puddle, 1.2)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			return wink(ps, item, w)
		end,
	}
end
