-- RULLO LEVAPELUCCHI (stella N, melee): la rullata che incolla il nemico al pavimento resta. Al primo colpo
-- e poi ogni quattro un RULLO LEVAPELUCCHI GIGANTE, col manico blu, scende dietro il nemico e passa sulla
-- corsia accesa come un rullo compressore: "UNA RULLATA!". Chi ci finisce sotto resta incollato al foglio
-- adesivo e viene trascinato via fra nuvole di pelucchi: "APPICCICATO!". In fondo il foglio si strappa,
-- "STRAPP!", e lui vola via insieme a tutti i pelucchi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LINT = Color3.fromRGB(170, 170, 180)

	local function roll(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.rollBusy = G.now() + 3.2
		local k = S.mul(item)
		local cR = Color3.fromRGB(250, 250, 245)
		local cH = item.colors[2] or Color3.fromRGB(50, 110, 220)
		local c = G.fxColor(item.fx, cH)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = P - d * 7
		local B = P + d * 8
		local L = 3
		local R = 2.4
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(6, R * 2, R * 2), color = cR, mat = "SmoothPlastic", transp = 0.1, life = L })
		local stick = S.part({ size = Vector3.new(0.6, 0.6, 7), color = cH, life = L })
		local st = { pos = A + UP * (R + 14), ang = 0 }
		local side = Vector3.new(-d.Z, 0, d.X)
		S.loop(function()
			if not drum.Parent then
				return false
			end
			local axis = CFrame.lookAt(st.pos, st.pos + side)
			drum.CFrame = axis * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.ang, 0, 0)
			stick.CFrame = CFrame.lookAt(st.pos - d * 3.2 + UP * 2.2, st.pos) * CFrame.new(0, 0, -0.3)
			return true
		end, L)
		local len = (B - A).Magnitude
		S.part({ size = Vector3.new(6, 0.1, len), color = c, neon = true, transp = 0.5, life = 0.8, cf = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08) })
		S.warn(P, 3, 0.8, c)
		S.say(P + UP * 9, "UNA RULLATA!", cH, 0.8)
		local top = st.pos
		S.anim(0.4, function(a)
			st.pos = top:Lerp(A + UP * R, S.ease.bounce(a))
		end)
		local caught = {}
		G.after(0.8, function()
			if not u.alive then
				return
			end
			local seen = {}
			local last = A + UP * R
			S.anim(1, function(a)
				local p = (A + UP * R):Lerp(B + UP * R, a)
				st.ang = st.ang - (p - last).Magnitude / R
				local hits = S.sweep(u, last, p, R, 5 * k, { knock = 0, fx = item.fx, bag = w }, seen)
				for i = 1, #hits do
					caught[#caught + 1] = hits[i]
					S.status(hits[i], "glue", 1.6, 1, u)
					S.show("label", G.pos(hits[i]) + UP * 4, { tx = "APPICCICATO!", c = cH, size = 1 })
				end
				for i = 1, #caught do
					local v = caught[i]
					if v.alive then
						local dv = p + d * 1.5 - G.pos(v)
						G.pull(v, Vector3.new(dv.X, 0, dv.Z) * 0.5)
					end
				end
				if math.floor(a * 6) ~= math.floor((a - 0.02) * 6) then
					S.show("props", p - UP * R, { mode = "ball", c = LINT, n = 4, size = 0.35 })
				end
				st.pos = p
				last = p
			end, function()
				S.warn(B, 4, 0.6, c)
			end)
		end, "levapelucchi rullata")
		G.after(2.45, function()
			if not u.alive then
				return
			end
			S.show("label", B + UP * 6, { tx = "STRAPP!", c = cH, size = 1.4 })
			S.show("props", B + UP * 2, { mode = "ball", c = LINT, c2 = cR, n = 14, size = 0.45 })
			local _, got = S.hit(u, B, 4, 7 * k, { knock = 22, up = 12, fx = item.fx, bag = w })
			local done = {}
			for i = 1, #got do
				done[got[i].u] = true
			end
			-- chi e' rimasto incollato al foglio viene strappato via anche se non e' arrivato in fondo
			for i = 1, #caught do
				if not done[caught[i]] then
					S.hitOne(u, caught[i], 7 * k, { knock = 22, up = 12, fx = item.fx, bag = w })
				end
			end
			local sheet = S.part({ size = Vector3.new(6, 0.1, 4), color = cR, transp = 0.2, life = 0.8, cf = CFrame.new(B + UP * 2) })
			S.fly(sheet, B + UP * 2, B + d * 6 + UP * 7, 0.5, 2, function()
				S.fade(sheet, 0.2)
			end)
			local p0 = st.pos
			S.anim(0.4, function(a)
				st.pos = p0 + UP * 12 * a
			end, function()
				S.fade(drum, 0.15)
				S.fade(stick, 0.15)
			end)
		end, "levapelucchi strappo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.rollBusy or 0) then
				return
			end
			roll(ps, item, w)
		end,
	}
end
