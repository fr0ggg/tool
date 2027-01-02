-- REGINA DELLE NEVI (stella G, evocazione): la regina congela con lo sguardo come sempre. Ogni tanto alza
-- la mano e davanti a lei sale dal suolo uno specchio di ghiaccio incorniciato di brina. "CRACK!": lo
-- specchio va in frantumi e sei schegge volano attorno al nemico, girandogli intorno in un cerchio che si
-- stringe (l'anello azzurro a terra). Poi "GELO!": le schegge si chiudono tutte insieme e lo congelano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local FROST = Color3.fromRGB(240, 250, 255)
	local N = 6

	local function mirror(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		S.hold(me, 2.4)
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.25)
		local M = S.ground(me.pos + d * 3.5)
		local glass = S.part({ size = Vector3.new(3, 5, 0.3), color = c, neon = true, transp = 0.35, life = 2.5 })
		local frame = S.part({ size = Vector3.new(3.6, 5.6, 0.2), color = FROST, mat = "Ice", life = 2.5 })
		S.anim(0.4, function(a)
			local cf = S.face(M + UP * (2.8 * S.ease.back(a) - 0.2), d)
			if glass.Parent then
				glass.CFrame = cf * CFrame.new(0, 0, -0.15)
				frame.CFrame = cf
			end
		end)
		S.say(model, "GUARDA IL GHIACCIO...", c, 0.8)
		local st = { shards = {} }
		G.after(0.6, function()
			if model.Parent then
				S.pose(model, "ArmR", CFrame.new(), 0.25)
			end
			if not (me.alive and S.alive(rec) and glass.Parent) then
				return
			end
			-- CRACK: lo specchio si spezza in schegge
			local mp = glass.Position
			S.remove(glass)
			S.fade(frame, 0.3)
			S.show("label", mp + UP * 4, { tx = "CRACK!", c = c, size = 1.2 })
			local P = S.ground(G.pos(t))
			st.P = P
			S.warn(P, 4, 1.45, c)
			S.show("ring", P, { c = c, r = 6, n = 2 })
			for i = 1, N do
				st.shards[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.8, 0.9), color = c, neon = true, transp = 0.2, cf = CFrame.new(mp), life = 2 })
			end
			local t0 = G.now()
			S.loop(function()
				local tt = G.now() - t0
				if not S.alive(rec) or tt > 1.25 then
					return false
				end
				local r
				if tt < 0.35 then
					r = nil
				else
					r = 6 - 3 * math.min(1, (tt - 0.35) / 0.8)
				end
				for i = 1, N do
					local s = st.shards[i]
					if s.Parent then
						local ang = i / N * math.pi * 2 + tt * 5
						local ringPos = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (r or 6) + UP * 2.5
						local p = ringPos
						if not r then
							p = mp:Lerp(ringPos, tt / 0.35)
						end
						s.CFrame = CFrame.lookAt(p, P + UP * 2.5) * CFrame.Angles(0, 0, tt * 8)
					end
				end
				return true
			end, 1.4)
		end, "regina specchio")
		-- GELO: le schegge si chiudono sul nemico
		G.after(1.9, function()
			local P = st.P
			for i = 1, #st.shards do
				local s = st.shards[i]
				if s.Parent then
					S.fly(s, s.Position, (P or s.Position) + UP * 2.5, 0.12, 0, function()
						S.remove(s)
					end)
				end
			end
			if not (P and me.alive and S.alive(rec)) then
				return
			end
			G.after(0.12, function()
				S.show("label", P + UP * 6, { tx = "GELO!", c = FROST, size = 1.4 })
				S.fx("nova", { c = c, pos = P + UP * 2, r = 5 })
				S.show("sparkle", P + UP * 2, { c = FROST, n = 14 })
				S.hit(me, P, 4, 12 * k, { knock = 15, freeze = 1.2, fx = item.fx, bag = rec })
			end, "regina gelo")
		end, "regina chiusura")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 9, range = 38, pause = 2.4, fn = function(me, t)
				return mirror(me, t, rec)
			end }
		end,
	}
end
