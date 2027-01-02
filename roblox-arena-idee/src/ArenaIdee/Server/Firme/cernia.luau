-- CERNIA (stella I, summon): la cernia enorme morde come sempre, ma ogni tanto si gonfia e fa il suo verso
-- da padrona di casa, un "BUUUM..." profondo che fa tremare il prato. Poi spalanca la boccona: davanti a
-- lei si accende un cono e l'acqua comincia a correre verso la bocca (l'avviso). "SLUUURP!": il RISUCCHIO
-- trascina dentro chi sta nel cono, e "GLOMP!" la bocca si chiude di colpo. La cernia mastica, si
-- ricarica un po' di vita e fa un ruttino di bolle: "BURP."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(120, 85, 55)
	local WATER = Color3.fromRGB(120, 210, 255)
	local N = 6

	local function slurp(me, t, rec)
		local model = me.model
		if me.risucchio or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		me.risucchio = true
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local okS, sc0 = pcall(function()
			return model:GetScale()
		end)
		local sc = (okS and type(sc0) == "number") and math.max(0.3, sc0) or 1
		local h = S.height(model)
		local front = math.clamp(h * 0.8, 2, 6)
		local mouth = S.ground(me.pos) + d * front + UP * math.min(h * 0.5, 3)
		local RANGE = 18
		-- il verso da padrona di casa
		S.grow(model, sc, sc * 1.15, 0.3)
		S.say(model, "BUUUM...", BROWN, 0.8)
		S.show("ring", S.ground(me.pos) + UP * 0.3, { c = BROWN, r = 10, dur = 0.6 })
		S.shake(me.pos, 0.6)
		local streaks = {}
		for i = 1, N do
			streaks[i] = S.part({ size = Vector3.new(0.2, 0.2, 2.2), color = c, neon = true, transp = 1, life = 2.2 })
		end
		S.seq({
			-- bocca aperta, l'acqua corre verso di lei
			{ 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.grow(model, sc * 1.15, sc, 0.3)
				S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.25)
				S.fx("cone", { c = c, dir = d, from = mouth, range = RANGE })
				S.warn(P, 3, 0.85, c)
				S.loop(function(dt, tt)
					if not (streaks[1].Parent and me.alive) or tt > 1.2 then
						for i = 1, N do
							if streaks[i].Parent then
								streaks[i].Transparency = 1
							end
						end
						return false
					end
					for i = 1, N do
						local a = ((tt * 1.6 + i / N) % 1)
						local ang = math.rad(-25 + (i - 1) * 50 / (N - 1))
						local dir = CFrame.Angles(0, ang, 0):VectorToWorldSpace(d)
						local p = mouth + dir * (RANGE * (1 - a)) - UP * (0.8 * (1 - a))
						streaks[i].CFrame = S.face(p, -dir)
						streaks[i].Transparency = 0.2 + 0.6 * (1 - a)
					end
					return true
				end, 1.3)
			end },
			-- SLUUURP: il risucchio
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", mouth + UP * 4, { tx = "SLUUURP!", c = c, size = 1.2 })
				S.warn(S.ground(mouth + d * 2.5), 4, 0.6, c)
				S.cone(me, S.ground(mouth), d, RANGE, 50, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				local all = S.targets(me.team, S.ground(mouth + d * RANGE * 0.5), RANGE * 0.6)
				for i = 1, #all do
					local o = all[i].u
					local v = G.flatDir(G.pos(o), mouth)
					local toward = G.flatDir(mouth, G.pos(o))
					local dist = (Vector3.new(G.pos(o).X - mouth.X, 0, G.pos(o).Z - mouth.Z)).Magnitude
					if o.alive and toward:Dot(d) > 0.85 and dist <= RANGE then
						G.knock(o, v * math.clamp(dist * 4, 20, 70) + UP * 10)
					end
				end
			end },
			-- GLOMP: la bocca si chiude
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Jaw", CFrame.new(), 0.08)
				S.show("label", mouth + UP * 5, { tx = "GLOMP!", c = BROWN, size = 1.4 })
				S.fx("bite", { model = model, pos = mouth })
				local n = S.hit(me, S.ground(mouth + d * 2.5), 4, 9 * k, { knock = 25, stun = 0.6, fx = item.fx, bag = rec })
				if n and n > 0 then
					G.heal(me, 25, me)
				end
			end },
			{ 2.4, function()
				if me.alive and model.Parent then
					S.say(model, "BURP.", BROWN, 0.7)
					S.show("glyphs", mouth + UP, { tx = "o O o", c = WATER, n = 5, mode = "rise" })
				end
				me.risucchio = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 22,
				pause = 2.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return slurp(me, t, rec)
				end,
			}
		end,
	}
end
