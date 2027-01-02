-- DIAPASON (stella L, aura): la vibrazione acuta che blocca chi ti sta vicino resta. In piu' sopra il nemico
-- appare un diapason gigante appeso come un pendolo: "SEI STONATO!". Oscilla e gli da' un bel "TOC!" in
-- testa... e adesso a vibrare e' LUI: trema tutto, "MMMMMMM", mentre una barra sale verso la nota giusta.
-- Quando arriva al LA perfetto, "LAAA!", la nota esce tutta insieme dal nemico e stordisce chi gli sta attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(205, 215, 230)
	local NOTE = Color3.fromRGB(150, 120, 255)

	local function tune(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, NOTE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local tL = S.part({ size = Vector3.new(0.6, 5, 0.6), color = cS, mat = "Metal", life = L })
		local tR = S.part({ size = Vector3.new(0.6, 5, 0.6), color = cS, mat = "Metal", life = L })
		local bend = S.part({ size = Vector3.new(2.6, 0.6, 0.6), color = cS, mat = "Metal", life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.5, 0.5), color = cS, mat = "Metal", life = L })
		local piv = P + UP * 12.5
		local st = { ang = -1.7, vib = 0 }
		S.loop(function(dt, t)
			if not tL.Parent then
				return false
			end
			-- appeso per il manico: oscilla attorno all'asse "side"
			local cf = CFrame.lookAt(piv, piv + d) * CFrame.Angles(st.ang, 0, 0)
			local v = math.sin(t * 70) * 0.15 * st.vib
			stem.CFrame = cf * CFrame.new(0, -1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bend.CFrame = cf * CFrame.new(0, -3.2, 0)
			tL.CFrame = cf * CFrame.new(-1 - v, -5.6, 0)
			tR.CFrame = cf * CFrame.new(1 + v, -5.6, 0)
			return t < L
		end, L)
		S.say(piv, "SEI STONATO!", cS, 0.7)
		S.warn(P, 3.5, 0.8, c)
		S.anim(0.6, function(a)
			st.ang = -1.7 + 0.3 * math.sin(a * math.pi)
		end)
		S.seq({
			{ 0.7, function()
				S.anim(0.15, function(a)
					st.ang = -1.7 + 1.75 * a * a
				end)
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				st.vib = 1
				S.show("label", P + UP * 7, { tx = "TOC!", c = cS, size = 1.2 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = bag })
				S.warn(P, 4, 1.1, c)
				S.show("meter", P + UP * 8, { tx = "LA 440", c = c, dur = 1.6 })
				S.anim(0.4, function(a)
					st.ang = 0.05 - 0.6 * S.ease.out(a)
				end)
			end },
		})
		local side8 = 1
		for i = 1, 3 do
			G.after(1.1 + i * 0.25, function()
				if not (u.alive and e.alive) then
					return
				end
				side8 = -side8
				S.say(G.pos(e) + UP * 4, string.rep("M", 3 + i * 2), c, 0.25)
				S.show("ring", G.pos(e), { c = c, r = 2 + i })
				S.hitOne(u, e, 1.5 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
				G.knock(e, side * 10 * side8)
			end, "diapason")
		end
		S.seq({
			{ 2.0, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 6, 0.65, c)
				S.show("tint", e.model, { c = c, dur = 0.65 })
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				st.vib = 0
				S.show("label", P + UP * 8, { tx = "LAAA!", c = c, size = 1.5 })
				S.show("spot", P, { c = c, r = 3, dur = 0.6 })
				S.show("ring", P + UP, { c = c, r = 7, n = 3 })
				S.hit(u, P, 6, 9 * k, { knock = 14, up = 10, stun = 1.2, fx = item.fx, bag = bag })
			end },
			{ 2.95, function()
				S.fade(tL, 0.3)
				S.fade(tR, 0.3)
				S.fade(bend, 0.3)
				S.fade(stem, 0.3)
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
				tune(ps, item)
			end, "diapason")
		end,
	}
end
