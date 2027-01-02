-- BIGODINI (stella N, shoot): i ventagli di bigodini restano. Al primo colpo e poi ogni quattro tre BIGODINI
-- giganti rosa e azzurri atterrano attorno al nemico e girano come rulli (il cerchio e' l'avviso):
-- "ARRICCIA!", un nastro di raso gli si avvolge attorno a spirale, giro dopo giro, come un ricciolo
-- perfetto. Ma un ricciolo e' una MOLLA: si schiaccia, "TRRR...", e "BOING!" lo spara in aria, mentre i
-- bigodini saltano via come tappi: "POP POP POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 12

	local function curl(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or Color3.fromRGB(255, 130, 190)
		local cA = item.colors[2] or Color3.fromRGB(120, 200, 255)
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local rolls, ribbon = {}, {}
		local spots = {}
		for i = 1, 3 do
			local a = (i / 3) * math.pi * 2
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.4
			rolls[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.5, 1.5), color = (i == 2) and cA or cP, mat = "SmoothPlastic", life = L })
		end
		for i = 1, N do
			ribbon[i] = S.part({ size = Vector3.new(0.9, 0.25, 0.35), color = (i % 2 == 0) and cA or cP, mat = "Fabric", transp = 1, life = L })
		end
		local st = { drop = 18, spin = 0, coil = 0, h = 1, rot = 0, flown = false }
		S.loop(function(dt, t)
			if not ribbon[1].Parent then
				return false
			end
			st.rot = st.rot + dt * st.spin
			if not st.flown then
				for i = 1, 3 do
					rolls[i].CFrame = CFrame.new(spots[i] + UP * (1.3 + st.drop)) * CFrame.Angles(0, st.rot * 0.2, math.pi / 2) * CFrame.Angles(st.rot, 0, 0)
				end
			end
			for i = 1, N do
				local f = i / N
				local a = f * math.pi * 2 * 3 + st.rot * 0.5
				local p = P + Vector3.new(math.cos(a) * 1.8, 0.4 + f * 5 * st.h, math.sin(a) * 1.8)
				ribbon[i].Transparency = (f <= st.coil) and 0.05 or 1
				ribbon[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			return true
		end, L)
		-- i bigodini cadono attorno e cominciano a girare
		S.warn(P, 3, 0.8, c)
		S.anim(0.3, function(a)
			st.drop = 18 * (1 - a * a)
		end, function()
			S.show("label", P + UP * 5, { tx = "TOC TOC TOC!", c = cA, size = 0.8 })
			st.spin = 10
		end)
		G.after(0.4, function()
			S.say(P + UP * 7, "ARRICCIA!", cP, 0.7)
			S.anim(1, function(a)
				st.coil = a
			end)
		end, "bigodini arriccia")
		G.after(0.85, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.hit(u, P, 3, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = w })
			S.show("glyphs", P + UP * 3, { tx = "@", c = cP, n = 4, mode = "spin" })
		end, "bigodini giro")
		-- il ricciolo si schiaccia come una molla...
		G.after(1.45, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.warn(P, 3.4, 0.75, cA)
			S.say(P + UP * 6, "TRRR...", cA, 0.5)
			S.hit(u, P, 3, 2 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = w })
			S.anim(0.6, function(a)
				st.h = 1 - 0.6 * a
				st.spin = 10 + a * 20
			end)
		end, "bigodini molla")
		-- ... e BOING!
		G.after(2.2, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 7, { tx = "BOING!", c = cP, size = 1.4 })
			S.show("ring", P + UP, { c = cP, n = 2, r = 4 })
			local _, list = S.hit(u, P, 3.4, 7 * k, { knock = 6, up = 34, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "confuse", 1.2, 1, u)
			end
			S.anim(0.25, function(a)
				st.h = 0.4 + a * 1.4
			end, function()
				for i = 1, N do
					S.fade(ribbon[i], 0.4)
				end
			end)
			st.flown = true
			S.show("label", P + UP * 4, { tx = "POP POP POP!", c = cA, size = 0.9 })
			for i = 1, 3 do
				local r = rolls[i]
				local out = spots[i] + (spots[i] - P) * 2 + UP * 2
				S.fly(r, r.Position, out, 0.6, 7, function()
					S.fade(r, 0.2)
				end, 3)
			end
		end, "bigodini boing")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			curl(ps, item, w)
		end,
	}
end
