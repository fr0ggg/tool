-- ZEBRA (stella E, cavalcatura): la zebra carica come sempre. Ogni tanto scalpita ("IIIH!") e le sue
-- strisce si staccano dal manto volando a terra davanti a lei, verso il nemico: diventano un passaggio
-- pedonale bianco e nero. Le strisce lampeggiano (avviso), poi la zebra lo attraversa al galoppo e il
-- passaggio si accende: chi ci sta sopra resta ipnotizzato e gira in tondo, con le spirali sulla testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BLACK = Color3.fromRGB(25, 25, 25)

	local function crossing(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 90, 255))
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local dist = math.clamp((G.pos(t) - from).Magnitude + 6, 12, 30)
		local N = 7
		S.hold(me, 2.6)
		me.facing = dir
		S.say(model, "IIIH!", WHITE, 0.8)
		S.pose(model, "LegFL", CFrame.Angles(math.rad(-50), 0, 0), 0.1)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-50), 0, 0), 0.1)
		-- le strisce si staccano dal manto e si posano in fila (0,5 s)
		local stripes = {}
		local gap = dist / N
		for i = 1, N do
			local s = S.part({ size = Vector3.new(5, 0.12, gap * 0.5), color = WHITE, life = 2.8 })
			local land = S.ground(from + dir * (i * gap)) + UP * 0.08
			stripes[i] = { p = s, land = land }
			S.fly(s, from + UP * 3, land, 0.3 + i * 0.03, 3, function()
				if s.Parent then
					s.CFrame = S.face(land, dir)
				end
			end)
		end
		-- lampeggiano bianco/nero: e' l'avviso
		local hit = false
		S.anim(1.1, function(a)
			for i = 1, N do
				local s = stripes[i].p
				if s.Parent and a > 0.45 then
					s.Color = (math.floor(a * 12 + i) % 2 == 0) and WHITE or BLACK
				end
			end
		end)
		S.seq({
			{ 0.25, function()
				S.warn(S.ground(from + dir * (dist - 6)), 3, 1.3, c)
				if model.Parent then
					S.pose(model, "LegFL", CFrame.new(), 0.15)
					S.pose(model, "LegFR", CFrame.new(), 0.15)
				end
			end },
			-- il galoppo sul passaggio (0,5 s)
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local start = me.pos
				local goal = S.ground(from + dir * dist)
				S.fx("dash", { model = model, c = WHITE })
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(start:Lerp(goal, a))
						me.facing = dir
						local i = math.clamp(math.floor(a * N) + 1, 1, N)
						local s = stripes[i].p
						if s.Parent then
							s.Color = c
							s.Material = Enum.Material.Neon
						end
					end
				end, function()
					if hit or not (me.alive and S.alive(rec)) then
						return
					end
					hit = true
					local a = from + UP
					local b = from + dir * dist + UP
					local n = S.line(me, a, b, 2.6, 9 * k, { knock = 10, fx = item.fx, bag = rec })
					local list = S.targets(me.team, from + dir * (dist / 2), dist / 2 + 2)
					for i = 1, #list do
						local o = list[i].u
						if G.hitDist(o, a, b) <= 2.6 + (o.radius or 1) then
							S.status(o, "confuse", 1.2, 1, me)
							S.show("glyphs", o, { tx = "@", c = c, n = 4, mode = "swirl", dur = 1.2 })
						end
					end
					if n > 0 then
						S.show("label", from + dir * (dist / 2) + UP * 5, { tx = "IPNOTIZZATO!", c = c })
					end
					for i = 1, N do
						S.fade(stripes[i].p, 0.6)
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.6,
				fn = function(me, t)
					return crossing(me, t, rec)
				end,
			}
		end,
	}
end
