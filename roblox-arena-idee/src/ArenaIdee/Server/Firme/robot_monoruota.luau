-- ROBOT MONORUOTA (stella N, mount): il robot su una ruota sola carica e lascia la scia d'olio come sempre.
-- Ogni tanto pero' fa "GIRO GIRO!": sfreccia in tondo attorno al nemico e sgocciola un ANELLO D'OLIO
-- tutto intorno (il cerchio e' l'avviso). Quando l'anello e' chiuso il prato diventa una pista di
-- pattinaggio: "SCIVOLONE!", chi c'e' dentro slitta e rallenta. Poi il robot si mette in posa, ruota
-- sola e braccia larghe, "EQUILIBRIO PERFETTO!", e taglia dritto per il centro come una palla da bowling.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OIL = Color3.fromRGB(25, 22, 30)
	local SHINE = Color3.fromRGB(255, 230, 60)

	local function ring(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[2] or SHINE
		local c = G.fxColor(item.fx, cS)
		S.hold(me, 2.7)
		local T = S.ground(G.pos(t))
		local R = 5.5
		local O = me.pos
		local a0 = math.atan2(O.Z - T.Z, O.X - T.X)
		S.say(model, "GIRO GIRO!", cS, 0.7)
		S.warn(T, R + 0.5, 1.1, c)
		local drops = {}
		local N = 8
		local from = O
		local start = S.ground(T + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R)
		S.anim(0.2, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(start, a))
			end
		end)
		G.after(0.2, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local placed = 0
			S.anim(0.85, function(a)
				if not me.alive then
					return
				end
				local ang = a0 + a * math.pi * 2
				local p = S.ground(T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
				me.pos = p
				me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
				while placed < math.floor(a * N + 0.001) and placed < N do
					placed = placed + 1
					drops[placed] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.6, 3.6), color = OIL, mat = "Glass", transp = 0.15, life = 2.8, cf = CFrame.new(p + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				end
			end)
		end, "monoruota giro")
		S.seq({
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 6, { tx = "SCIVOLONE!", c = cS, size = 1.2 })
				S.show("sparkle", T + UP, { c = cS, n = 8 })
				local _, list = S.hit(me, T, R + 0.5, 4 * k, { knock = 4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "slow", 1.8)
				end
				S.say(model, "EQUILIBRIO PERFETTO!", cS, 0.7)
				S.warn(T, 3.5, 0.65, c)
			end },
			{ 1.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local A = me.pos
				local d = G.flatDir(A, T)
				local B = S.ground(T + d * R)
				me.facing = d
				local seen = {}
				local last = A + UP * 1.5
				S.anim(0.3, function(a)
					if not me.alive then
						return
					end
					me.pos = S.ground(A:Lerp(B, a))
					local now = me.pos + UP * 1.5
					S.sweep(me, last, now, 2.2, 7 * k, { knock = 18, up = 8, fx = item.fx, bag = rec }, seen)
					last = now
				end, function()
					S.show("label", T + UP * 7, { tx = "STRIKE D'OLIO!", c = cS, size = 1.1 })
					S.show("props", T + UP, { mode = "ball", c = OIL, c2 = cS, n = 8, size = 0.4 })
				end)
			end },
			{ 2.4, function()
				for i = 1, #drops do
					S.fade(drops[i], 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 6, range = 26, pause = 2.7, next = G.now() + 0.4, fn = function(me, t)
				return ring(me, t, rec)
			end }
		end,
	}
end
