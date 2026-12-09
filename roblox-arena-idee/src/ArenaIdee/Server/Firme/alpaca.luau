-- ALPACA (stella E, creatura): sputa come sempre, ma ogni tanto si ferma, fissa il nemico e mastica
-- "GNAM GNAM..." con le guance che si gonfiano e sgonfiano; intanto sotto il nemico si accende il
-- cerchio. Poi "PTUI!": una palla di bava verde ad arco. Chi la prende si ritrova una nuvoletta
-- puzzolente sopra la testa che lo segue per tre secondi e rallenta lui e chiunque gli stia vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOO = Color3.fromRGB(150, 220, 70)
	local STINK = Color3.fromRGB(120, 160, 60)
	local WOOL = Color3.fromRGB(240, 225, 195)

	local function stink(me, rec, o)
		local cloud = S.part({ shape = "Ball", size = Vector3.new(3, 1.6, 3), color = STINK, transp = 0.45, life = 3.4 })
		S.show("label", o, { tx = "PUZZA!", c = GOO })
		local nextTick = 0
		S.loop(function(dt, t)
			if not (cloud.Parent and o.alive and S.alive(rec)) or t > 3 then
				S.remove(cloud)
				return false
			end
			local p = G.pos(o) + UP * (3.6 + math.sin(t * 5) * 0.2)
			cloud.CFrame = CFrame.new(p) * CFrame.Angles(0, t * 2, 0)
			if t >= nextTick then
				nextTick = t + 0.5
				local list = S.targets(me.team, G.pos(o), 4)
				for i = 1, #list do
					S.status(list[i].u, "slow", 0.6, 0.5, me)
				end
				S.show("glyphs", p, { tx = "~", c = GOO, n = 3, mode = "rise" })
			end
			return true
		end, 3.5)
	end

	local function spit(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOO)
		S.hold(me, 2.2)
		local h = math.clamp(me.height or 3, 2, 7)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local function mouth()
			return G.pos(me) + me.facing * (h * 0.45) + UP * (h * 0.85)
		end
		-- 1) mastica: le guance si gonfiano e sgonfiano
		local cheeks = {}
		for i = 1, 2 do
			cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = WOOL, mat = "Fabric", life = 1.1 })
		end
		S.say(model, "GNAM GNAM...", WOOL, 0.9)
		S.anim(1, function(a)
			if not me.alive then
				return
			end
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			local s = h * (0.12 + 0.1 * math.abs(math.sin(a * math.pi * 3)) + 0.08 * a)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				cheeks[i].Size = Vector3.new(s, s, s)
				cheeks[i].CFrame = CFrame.new(mouth() - me.facing * 0.3 + side * (sg * h * 0.12))
			end
		end, function()
			S.remove(cheeks[1])
			S.remove(cheeks[2])
		end)
		local spot = S.ground(G.pos(t))
		S.warn(spot, 3, 1, c)
		-- 2) PTUI!
		G.after(1, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(model, "PTUI!", c, 0.6)
			local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, mat = "Glass", transp = 0.15, life = 1.5 })
			S.fly(ball, mouth(), spot + UP * 1.2, 0.35, 3, function()
				S.remove(ball)
				S.fx("pop", { pos = spot + UP, r = 3, c = c })
				local _, list = S.hit(me, spot, 3, 7 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
				for i = 1, #list do
					stink(me, rec, list[i].u)
				end
				if model.Parent then
					S.say(model, "HMPF.", WOOL, 0.7)
				end
			end)
		end, "sputo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 0.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return spit(me, t, rec)
				end,
			}
		end,
	}
end
