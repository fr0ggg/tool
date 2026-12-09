-- ROBOT MONORUOTA (stella N, mount): il robot su una ruota sola carica e lascia la scia d'olio come sempre.
-- Ogni tanto pero' fa "GIRO GIRO!": sfreccia in tondo attorno al nemico e sgocciola un ANELLO D'OLIO
-- (il cerchio e' l'avviso): "SCIVOLONE!", chi c'e' dentro slitta e rallenta. Poi il robot vuole tagliare
-- per il centro, ma e' sul suo stesso olio: la ruota gira a vuoto, "SGRRR! SGRRR!", schizzando goccioline
-- dietro di se' mentre la striscia avvisa... finche' trova l'asciutto: "PRESA!", e parte come un razzo
-- attraversando l'anello e travolgendo il nemico.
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
		S.hold(me, 3.1)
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
		local cW = item.colors[1] or Color3.fromRGB(190, 195, 205)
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
			end },
			{ 1.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- punta il centro: la ruota gira a vuoto sull'olio
				local O2 = me.pos
				local dd = G.flatDir(O2, T)
				if dd.Magnitude < 0.1 then
					dd = Vector3.new(1, 0, 0)
				end
				me.facing = dd
				local far = S.ground(T + dd * R)
				local m = (O2 + far) / 2
				S.part({ size = Vector3.new(2.6, 0.1, (far - O2).Magnitude), color = c, neon = true, transp = 0.55, life = 1.05, cf = CFrame.lookAt(Vector3.new(m.X, T.Y + 0.15, m.Z), Vector3.new(far.X, T.Y + 0.15, far.Z)) })
				S.warn(T, 3.6, 1.05, c)
				S.say(model, "VIA!... SGRRR!", cS, 0.6)
				S.anim(1.0, function(a)
					if me.alive then
						me.pos = S.ground(O2 + dd * (math.sin(a * 60) * 0.25))
					end
				end)
				for j = 1, 4 do
					G.after(j * 0.2, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.show("label", O2 + UP * (4 + j * 0.3), { tx = "SGRRR!", c = cW, size = 0.6 })
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = OIL, mat = "Glass", life = 0.6 })
						local sd = Vector3.new(-dd.Z, 0, dd.X) * ((j % 2 == 0) and 1.5 or -1.5)
						S.fly(drop, O2 + UP * 0.6, S.ground(O2 - dd * 4 + sd), 0.35, 2, function()
							S.remove(drop)
						end)
					end, "monoruota spruzzo")
				end
				G.after(1.0, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					-- trova l'asciutto: parte come un razzo attraverso il centro
					S.say(model, "PRESA!", cS, 0.6)
					local seen = {}
					local last = O2 + UP
					S.anim(0.3, function(a)
						if not me.alive then
							return
						end
						local p = S.ground(O2:Lerp(far, a))
						me.pos = p
						S.sweep(me, last, p + UP, 3, 9 * k, { knock = 24, up = 8, fx = item.fx, bag = rec }, seen)
						last = p + UP
					end, function()
						S.show("label", T + UP * 7, { tx = "ZIUUUM!", c = cS, size = 1.2 })
						S.show("props", T + UP, { mode = "ball", c = OIL, c2 = cS, n = 8, size = 0.4 })
					end)
				end, "monoruota razzo")
			end },
			{ 2.9, function()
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
			u.special = { every = 6, range = 26, pause = 3.1, next = G.now() + 0.4, fn = function(me, t)
				return ring(me, t, rec)
			end }
		end,
	}
end
