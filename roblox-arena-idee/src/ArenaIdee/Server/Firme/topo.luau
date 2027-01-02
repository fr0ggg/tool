-- TOPO (stella D, creatura): i topolini restano uno sciame che morde. Il primo e' il capobanda: ogni
-- tanto si alza sulle zampe e fischia "FIIIU!". Sopra il nemico compare una fetta di formaggio che
-- gira (e a terra un cerchio giallo: l'avviso). Tutta la banda corre li' squittendo, lo solleva come
-- un formaggio "SQUIT SQUIT!" e lo trascina via di corsa; poi lo lascia cadere e si sparpaglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHEESE = Color3.fromRGB(255, 205, 60)

	local function heist(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CHEESE)
		local spot = S.ground(G.pos(t))
		local away = G.flatDir(me.pos, spot)
		local r = 4 * math.clamp(item.size or 1, 0.8, 1.6)
		S.hold(me, 1.8)
		S.pose(me.model, "LegFL", CFrame.Angles(-0.9, 0, 0), 0.2)
		S.pose(me.model, "LegFR", CFrame.Angles(-0.9, 0, 0), 0.2)
		S.say(me.model, "FIIIU!", Color3.new(1, 1, 1), 0.8)
		S.show("glyphs", me.model, { tx = "~", c = Color3.new(1, 1, 1), n = 4, mode = "rise" })
		-- la fetta di formaggio che gira sopra il bersaglio (resta ferma: e' il punto d'arrivo)
		local wedge = S.part({ shape = "Wedge", size = Vector3.new(1.2, 1.4, 2.2), color = c, mat = "SmoothPlastic", life = 2.2 })
		S.warn(spot, r, 0.8, c)
		S.anim(0.8, function(a)
			if wedge.Parent then
				wedge.CFrame = CFrame.new(spot + UP * (5.5 + math.sin(a * 12) * 0.3)) * CFrame.Angles(0, a * 10, 0)
			end
		end)
		-- la banda corre verso il formaggio
		local band = {}
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o.alive and o.model then
				band[#band + 1] = { u = o, from = o.pos }
				if o ~= me then
					S.hold(o, 1.8)
				end
			end
		end
		S.anim(0.75, function(a)
			for i = 1, #band do
				local b = band[i]
				if b.u.alive then
					local ang = i / #band * math.pi * 2
					b.u.pos = b.from:Lerp(spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (r * 0.6), S.ease.out(a))
				end
			end
		end, function()
			S.pose(me.model, "LegFL", CFrame.new(), 0.1)
			S.pose(me.model, "LegFR", CFrame.new(), 0.1)
			if not (me.alive and S.alive(rec)) then
				return
			end
			-- lo sollevano e lo portano via
			S.show("label", spot + UP * 4, { tx = "SQUIT SQUIT!", c = c })
			S.fx("pop", { pos = spot, r = r, c = c })
			local n = math.max(1, #band)
			S.hit(me, spot, r, (4 + n * 1.2) * k, { knock = 55, up = 45, stun = 0.6, fx = item.fx, bag = rec })
			if wedge.Parent then
				S.fly(wedge, wedge.Position, S.ground(spot + away * 12) + UP, 0.6, 3, function()
					S.fx("poof", { pos = wedge.Position, r = 2, c = c })
					S.remove(wedge)
				end, 2)
			end
			S.anim(0.6, function(a)
				for i = 1, #band do
					local b = band[i]
					if b.u.alive then
						local ang = i / #band * math.pi * 2
						b.u.pos = S.ground(spot + away * (12 * a) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (r * 0.6))
					end
				end
			end, function()
				for i = 1, #band do
					S.release(band[i].u)
				end
				if me.model and me.model.Parent then
					S.say(me.model, "SQUIIIT!", c, 0.6)
				end
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo il primo topino e' il capobanda
			if #rec.units > 1 then
				return
			end
			u.special = {
				every = 6,
				range = 22,
				pause = 1.8,
				fn = function(me, t)
					return heist(me, t, rec)
				end,
			}
		end,
	}
end
