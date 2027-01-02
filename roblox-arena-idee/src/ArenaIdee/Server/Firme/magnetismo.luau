-- MAGNETISMO (stella K, force): tiri a te i nemici come sempre. Al primo colpo e poi ogni tre, sul nemico
-- si accende una grossa "N" rossa: e' MAGNETIZZATO. Attorno a lui tre TOMBINI di ghisa si staccano dalla
-- strada ("ZZZMMM...") e gli girano attorno come monete impazzite, sempre piu' stretti (il cerchio
-- avvisa). Poi "CLANG!": gli si appiccicano addosso tutti insieme, pesantissimi, e lui arranca lento.
-- Alla fine la calamita si spegne e i tombini schizzano via: "TOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(60, 62, 70)
	local RED = Color3.fromRGB(230, 50, 50)

	local function covers(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local cN = item.colors[1] or RED
		local P = S.ground(G.pos(e))
		local discs, holes = {}, {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6
			holes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.6, 2.6), color = Color3.fromRGB(20, 20, 22), life = 2.8, cf = CFrame.new(q + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.6, 2.6), color = item.colors[2] or IRON, mat = "DiamondPlate", life = 2.8, cf = CFrame.new(q + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local st = { r = 6, h = 0.2, spin = 0, stick = false, out = 0 }
		S.loop(function(dt, t)
			if not discs[1].Parent then
				return false
			end
			local C = st.stick and S.ground(e.alive and G.pos(e) or P) or P
			for i = 1, 3 do
				local a = st.spin + i * math.pi * 2 / 3
				local v = Vector3.new(math.cos(a), 0, math.sin(a))
				local p = C + v * (st.r + st.out) + UP * (st.h + st.out * 0.6)
				discs[i].CFrame = CFrame.lookAt(p, p + v) * CFrame.Angles(0, math.pi / 2, t * 8 * (st.stick and 0 or 1))
			end
			return true
		end, 2.8)
		S.show("label", P + UP * 7, { tx = "N", c = cN, size = 1.6 })
		S.show("tint", e, { c = cN, dur = 1.6 })
		S.say(u.model, "ZZZMMM...", c, 0.8)
		S.fx("line", { c = c, from = G.pos(u) + UP * 2, to = P + UP * 3, w = 0.4 })
		S.anim(0.4, function(a)
			st.h = 0.2 + 2.8 * S.ease.back(a)
		end)
		S.warn(P, 3.5, 1.1, c)
		S.anim(1.1, function(a)
			st.r = 6 - 4.2 * a * a
			st.spin = a * a * 9
		end)
		S.seq({
			{ 0.5, function()
				for i = 1, 3 do
					if discs[i].Parent then
						S.show("sparkle", discs[i].Position, { c = c, n = 4 })
					end
				end
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				st.stick = true
				st.r = 1.4
				S.show("label", P + UP * 6, { tx = "CLANG!", c = c, size = 1.3 })
				S.shake(P, 0.7)
				local _, list = S.hit(u, P, 3.5, 9 * k, { knock = 0, stun = 0.4, slow = 2, fx = item.fx, bag = w })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "!", c = IRON, n = 4 })
				end
				S.say(P + UP * 5, "PESANTE!", IRON, 0.8)
			end },
			{ 1.6, function()
				if u.alive then
					S.warn(S.ground(e.alive and G.pos(e) or P), 4, 0.6, c)
				end
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				local C = S.ground(e.alive and G.pos(e) or P)
				S.show("label", C + UP * 6, { tx = "TOING!", c = cN, size = 1.1 })
				S.hit(u, C, 4, 3 * k, { knock = 22, up = 8, fx = item.fx, bag = w })
				S.anim(0.4, function(a)
					st.out = 9 * a
				end, function()
					for i = 1, 3 do
						S.fade(discs[i], 0.3)
						S.fade(holes[i], 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			covers(ps, item, w)
		end,
	}
end
