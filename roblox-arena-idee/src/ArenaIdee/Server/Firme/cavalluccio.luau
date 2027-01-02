-- CAVALLUCCIO MARINO (stella G, cavalcatura): il cavalluccio carica come sempre, ma ogni tanto si ferma,
-- arriccia la coda e dal muso a trombetta soffia sei bolle che vanno a mettersi in cerchio attorno al
-- nemico: la CORONA DI BOLLE si accende (l'avviso). Poi "CLIC!": il cavalluccio schiocca il muso, tutte
-- le bolle si chiudono di colpo al centro e scoppiano insieme, "BLOB!", con uno spruzzo che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 190, 255)
	local FOAM = Color3.fromRGB(225, 250, 255)

	local function crown(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local n = math.clamp(5 + (item.count or 1), 6, 9)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.hold(me, 2.3)
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, P)
		S.pose(model, "Tail", CFrame.Angles(math.rad(70), 0, 0), 0.3)
		S.say(model, "FFFUU...", FOAM, 0.6)
		local snout = me.pos + UP * math.clamp((me.height or 3) * 0.8, 2, 6) + me.facing * 1.5
		local bubbles, phase = {}, "float"
		for i = 1, n do
			local ang = (i / n) * math.pi * 2
			local spot = P + Vector3.new(math.cos(ang) * R, 2.2, math.sin(ang) * R)
			local b = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = c, mat = "Glass", transp = 0.45, life = 2.4 })
			bubbles[i] = { part = b, spot = spot }
			S.fly(b, snout, spot, 0.45 + i * 0.04, 3)
		end
		-- le bolle galleggiano su e giu' finche' non scatta il "CLIC!"
		S.loop(function(dt, tt)
			if phase ~= "float" or not S.alive(rec) then
				return false
			end
			if tt > 0.9 then
				for i = 1, n do
					local b = bubbles[i]
					if b.part.Parent then
						b.part.CFrame = CFrame.new(b.spot + UP * math.sin(tt * 6 + i) * 0.4)
					end
				end
			end
			return tt < 1.6
		end, 2)
		G.after(0.7, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.warn(P, R, 0.8, c)
			S.show("ring", P + UP * 2, { c = FOAM, r = R, dur = 0.8 })
			S.say(P + UP * 5, "CORONA DI BOLLE!", c, 0.7)
		end, "cavalluccio corona")
		G.after(1.5, function()
			phase = "close"
			S.pose(model, "Tail", CFrame.new(), 0.3)
			if not (me.alive and S.alive(rec)) then
				for i = 1, n do
					S.remove(bubbles[i].part)
				end
				return
			end
			S.say(model, "CLIC!", FOAM, 0.5)
			for i = 1, n do
				local b = bubbles[i]
				if b.part.Parent then
					S.fly(b.part, b.part.Position, P + UP * 2, 0.18, 0, function()
						S.remove(b.part)
					end)
				end
			end
			G.after(0.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("geyser", { c = c, pos = P, r = R * 0.8 })
				S.show("props", P + UP * 2, { mode = "ball", c = FOAM, c2 = c, n = 10, size = 0.5 })
				S.show("label", P + UP * 5, { tx = "BLOB!", c = FOAM, size = 1.3 })
				S.hit(me, P, R, 9 * k, { knock = 15, up = 10, slow = 1.5, fx = item.fx, bag = rec })
			end, "cavalluccio blob")
		end, "cavalluccio clic")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 2.2, fn = function(me, t)
				return crown(me, t, rec)
			end }
		end,
	}
end
