-- SEGNALIBRO (stella K, move): torni in un lampo alla pagina giusta come sempre. In piu' accanto al
-- nemico piomba un SEGNALIBRO gigante che si pianta per terra, con la cima piegata sopra di lui e la nappa
-- dorata appesa al cordoncino (il cerchio e' l'avviso). La nappa dondola come un pendolo, "TIC... TAC...",
-- e a ogni passaggio lo sfiora; poi si carica all'indietro, "TIENI IL SEGNO!", e lo colpisce: "DLONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIBBON = Color3.fromRGB(200, 30, 50)
	local GOLD = Color3.fromRGB(240, 190, 60)

	local function mark(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RIBBON
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 3.5
		local HT, LEN = 11, 8.6
		local pivot = P + UP * HT
		local L = 3.2
		local strip = S.part({ size = Vector3.new(1.8, HT, 0.12), color = cR, mat = "Fabric", life = L })
		local fold = S.part({ size = Vector3.new(3.6, 0.12, 1.8), color = cR, mat = "Fabric", life = L })
		local cord = S.part({ size = Vector3.new(0.12, 0.12, LEN), color = cG, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cG, mat = "Metal", life = L })
		local fringe = S.part({ size = Vector3.new(0.9, 1.4, 0.9), color = cG, mat = "Fabric", life = L })
		local st = { y = 22, th = 0 }
		local face = S.face(Q, side)
		S.loop(function(dt, t)
			if not strip.Parent then
				return false
			end
			strip.CFrame = face * CFrame.new(0, HT / 2 + st.y, 0)
			fold.CFrame = S.face((Q + P) / 2 + UP * (HT + st.y), d)
			local piv = pivot + UP * st.y
			local tas = piv + (d * math.sin(st.th) - UP * math.cos(st.th)) * LEN
			cord.CFrame = CFrame.lookAt((piv + tas) / 2, tas)
			knob.CFrame = CFrame.new(tas)
			fringe.CFrame = CFrame.lookAt(tas, tas + d) * CFrame.Angles(st.th, 0, 0) * CFrame.new(0, -1, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = 22 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = Q, r = 2 })
			S.show("label", Q + UP * 3, { tx = "TAC!", c = cR, size = 0.7 })
		end)
		S.warn(P, 3.2, 1.35, c)
		S.say(P + UP * 13, "SEGNATO!", cR, 0.6)
		-- dondola: passa sul nemico a 0.85 e 1.35
		G.after(0.35, function()
			S.anim(1, function(a)
				st.th = (0.35 + 0.4 * a) * math.sin(a * math.pi * 2)
			end)
		end, "segnalibro dondola")
		local ticks = { { 0.85, "TIC..." }, { 1.35, "TAC..." } }
		for i = 1, 2 do
			G.after(ticks[i][1], function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = ticks[i][2], c = cG, size = 0.7 })
				S.hit(u, P, 3.2, 1.6 * k, { knock = 4, fx = item.fx, bag = bag })
			end, "segnalibro tic")
		end
		-- carica all'indietro e colpo
		G.after(1.36, function()
			if not strip.Parent then
				return
			end
			S.say(P + UP * 13, "TIENI IL SEGNO!", cR, 0.6)
			S.warn(P, 3.4, 0.7, Color3.fromRGB(255, 80, 60))
			S.anim(0.5, function(a)
				st.th = -1.4 * S.ease.out(a)
			end)
		end, "segnalibro carica")
		G.after(1.9, function()
			if not strip.Parent then
				return
			end
			S.anim(0.4, function(a)
				st.th = -1.4 + 2.4 * a * a
			end, function()
				S.fade(strip, 0.4)
				S.fade(fold, 0.4)
				S.fade(cord, 0.4)
				S.fade(knob, 0.4)
				S.fade(fringe, 0.4)
			end)
		end, "segnalibro lascia")
		G.after(2.2, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "DLONG!", c = cG, size = 1.4 })
			S.show("sparkle", P + UP * 2, { c = cG, n = 8 })
			S.hit(u, P, 3.4, 7 * k, { knock = 28, up = 10, fx = item.fx, bag = bag })
		end, "segnalibro dlong")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				mark(ps, item)
			end, "segnalibro")
		end,
	}
end
