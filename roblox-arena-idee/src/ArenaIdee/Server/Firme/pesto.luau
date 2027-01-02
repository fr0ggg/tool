-- PESTO (stella K, buff): ti spalmi il pesto e i colpi tornano indietro come sempre. In piu' tre FOGLIE DI
-- BASILICO giganti ti girano attorno e acchiappano al volo i proiettili nemici ("FRUSH!"). Sopra il nemico
-- intanto scende una PIGNA enorme che gira (cerchio verde d'avviso) e gli cade in testa: "TOC!". Poi le
-- squame si aprono, "CRIC CRAC...", e i pinoli schizzano fuori tutto attorno come popcorn: "PINOLI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BASIL = Color3.fromRGB(60, 160, 60)
	local CONE = Color3.fromRGB(130, 80, 40)
	local NUT = Color3.fromRGB(245, 230, 190)

	local function pesto(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or BASIL
		local c = G.fxColor(item.fx, cL)
		-- le tre foglie che girano attorno e mangiano i proiettili
		local leaves = {}
		for i = 1, 3 do
			leaves[i] = S.part({ size = Vector3.new(0.3, 1.6, 3), color = cL, mat = "Grass", life = 6.2 })
		end
		local caught = 0
		S.say(u.model, "PROFUMO DI BASILICO!", cL, 0.9)
		S.loop(function(dt, t)
			if not (u.alive and u.root and leaves[1].Parent) then
				return false
			end
			local me = G.pos(u)
			for i = 1, 3 do
				local a = t * 3 + i * math.pi * 2 / 3
				local o = Vector3.new(math.cos(a), 0, math.sin(a)) * 3.6
				leaves[i].CFrame = CFrame.lookAt(me + o + UP * (0.5 + math.sin(t * 4 + i) * 0.5), me + o * 2) * CFrame.Angles(0, math.pi / 2, 0.4)
			end
			if caught < 4 then
				local list = S.projectiles(u, me, 6)
				for i = 1, #list do
					if caught < 4 then
						caught = caught + 1
						S.absorb(list[i])
						S.say(me + UP * 4, "FRUSH!", cL, 0.5)
						S.fx("poof", { c = cL, pos = list[i].pos or me, r = 1.5 })
					end
				end
			end
			return t < 6
		end, 6.1)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local top = P + UP * 14
		local L = 3.2
		local core = {}
		for i = 1, 3 do
			local r = 3.4 - i * 0.8
			core[i] = { p = S.part({ shape = "Ball", size = Vector3.new(r, r, r) * 1.4, color = CONE, mat = "Wood", life = L }), y = (i - 1) * 1.3 }
		end
		local scales = {}
		for i = 1, 6 do
			scales[i] = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.4, 1.8), color = CONE, mat = "Wood", life = L })
		end
		local st = { pos = top, spin = 0, open = 0 }
		S.loop(function(dt, t)
			if not core[1].p.Parent then
				return false
			end
			st.spin = st.spin + dt * (1 - st.open) * 6
			for i = 1, 3 do
				core[i].p.CFrame = CFrame.new(st.pos + UP * (1.6 + core[i].y))
			end
			for i = 1, 6 do
				local a = st.spin + i * math.pi / 3
				local o = Vector3.new(math.cos(a), 0, math.sin(a))
				local b = st.pos + UP * (1.2 + (i % 2) * 1.4) + o * 1.6
				scales[i].CFrame = CFrame.lookAt(b, b + o) * CFrame.Angles(-0.3 - st.open * 1.2, 0, 0)
			end
			return t < L - 0.05
		end, L)
		S.warn(P, 4.5, 0.9, c)
		S.say(core[3].p, "PIGNA!", CONE, 0.7)
		S.anim(0.9, function(a)
			st.pos = top:Lerp(P, a * a)
		end, function()
			S.show("label", P + UP * 7, { tx = "TOC!", c = CONE, size = 1.3 })
			S.fx("thud", { pos = P, r = 4 })
			S.shake(P, 0.6)
			if u.alive then
				S.hit(u, P, 4.5, 8 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
			end
		end)
		S.seq({
			{ 1.3, function()
				S.say(core[2].p, "CRIC CRAC...", NUT, 0.8)
				S.warn(P, 6.5, 0.7, c)
				S.anim(0.6, function(a)
					st.open = a
				end)
			end },
			{ 2.0, function()
				S.show("label", P + UP * 8, { tx = "PINOLI!", c = NUT, size = 1.2 })
				S.show("props", P + UP * 2, { c = NUT, n = 14, mode = "ball", dur = 0.8 })
				for i = 1, 6 do
					local o = Vector3.new(math.cos(i), 0, math.sin(i))
					local nut = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = NUT, life = 1 })
					S.fly(nut, P + UP * 2, S.ground(P + o * 6), 0.4, 4, function()
						S.fade(nut, 0.3)
					end)
				end
				if u.alive then
					S.hit(u, P, 6.5, 5 * k, { knock = 14, up = 12, fx = item.fx, bag = bag })
				end
			end },
			{ 2.6, function()
				for i = 1, 3 do
					S.fade(core[i].p, 0.4)
				end
				for i = 1, 6 do
					S.fade(scales[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				pesto(ps, item)
			end, "pesto")
		end,
	}
end
