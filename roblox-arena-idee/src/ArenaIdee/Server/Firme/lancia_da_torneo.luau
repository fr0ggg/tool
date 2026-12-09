-- LANCIA DA TORNEO (stella J, melee): le cariche di punta restano. Al primo colpo e poi ogni tre accanto
-- al nemico spunta la QUINTANA, il fantoccio girevole dei tornei: un palo con un braccio che da una parte
-- ha lo scudo e dall'altra il sacco di sabbia. Squilla la trombetta "TA-TA-TAAA!", una lancia gigante
-- parte al galoppo e centra lo scudo: "TOC!". Il braccio gira come un mulinello e il sacco spazza due
-- volte tutto il cerchio (l'avviso). Chi resta li' si prende la saccata. "CENTRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 235)
	local RED = Color3.fromRGB(205, 40, 45)
	local WOOD = Color3.fromRGB(130, 90, 50)
	local SACK = Color3.fromRGB(200, 175, 120)
	local ARM = 3.6

	local function quintana(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 3
		local life = 3.2
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.6, 0.6), color = WOOD, mat = "Wood", life = life })
		local bar = S.part({ size = Vector3.new(0.4, 0.4, ARM * 2), color = WOOD, mat = "Wood", life = life })
		local shield = S.part({ size = Vector3.new(2.2, 2.6, 0.3), color = c2, mat = "Wood", life = life })
		local sack = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.2, 1.8), color = SACK, mat = "Fabric", life = life })
		local st = { h = -6, ang = 0 }
		local function ends()
			local base = CFrame.new(Q + UP * (st.h + 5.6)) * CFrame.Angles(0, st.ang, 0)
			return base, (base * CFrame.new(0, 0, ARM)).Position, (base * CFrame.new(0, -1.2, -ARM)).Position
		end
		-- la quintana guarda verso di te: lo scudo dalla tua parte, il sacco dall'altra
		st.ang = math.atan2(d.X, d.Z)
		S.loop(function()
			if not pole.Parent then
				return false
			end
			local base, sh, sk = ends()
			pole.CFrame = CFrame.new(Q + UP * (st.h + 3)) * CFrame.Angles(0, 0, math.pi / 2)
			bar.CFrame = base
			shield.CFrame = CFrame.lookAt(sh, sh + (sh - base.Position))
			sack.CFrame = CFrame.new(sk)
			return true
		end, life)
		S.anim(0.3, function(a)
			st.h = -6 + 6 * S.ease.back(a)
		end)
		S.fx("uproot", { pos = Q, r = 2.5 })
		S.say(u.model, "TA-TA-TAAA!", c1, 0.9)
		S.warn(Q, ARM + 1.2, 1.4, c)
		-- la lancia gigante al galoppo verso lo scudo
		local _, sh0 = ends()
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.7, 0.7), color = c1, life = 1.6 })
		local guard = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2, 2.2), color = c2, mat = "Metal", life = 1.6 })
		local from = G.pos(u) + d * 2 + UP * 0.6
		S.anim(0.95, function(a)
			local hit = (sh0 - from) * S.ease.inOut(a)
			local tip = from + Vector3.new(hit.X, 0, hit.Z) + UP * 4.3
			local dir = G.flatDir(from, sh0)
			if dir.Magnitude < 0.1 then
				dir = d
			end
			shaft.CFrame = CFrame.lookAt(tip - dir * 3.5, tip) * CFrame.Angles(0, math.pi / 2, 0)
			guard.CFrame = CFrame.lookAt(tip - dir * 6, tip) * CFrame.Angles(0, math.pi / 2, 0)
		end, function()
			if not u.alive then
				return
			end
			S.show("label", sh0 + UP * 3, { tx = "TOC!", c = c1, size = 1.1 })
			S.fx("shieldhit", { model = u.model, pos = sh0 })
			S.fade(shaft, 0.3)
			S.fade(guard, 0.3)
			-- il mulinello: due giri, il sacco e lo scudo spazzano il cerchio
			local seens = { {}, {} }
			local a0 = st.ang
			local _, lastSh, lastSk = ends()
			S.anim(1, function(a)
				st.ang = a0 + S.ease.out(a) * math.pi * 4
				local _, nsh, nsk = ends()
				local lap = (a < 0.45) and 1 or 2
				local seen = seens[lap]
				S.sweep(u, lastSk, nsk, 2, 7 * k, { knock = 22, up = 6, fx = item.fx, bag = w }, seen)
				S.sweep(u, lastSh, nsh, 2, 7 * k, { knock = 22, up = 6, fx = item.fx, bag = w }, seen)
				lastSh, lastSk = nsh, nsk
			end, function()
				S.show("label", Q + UP * 8, { tx = "CENTRO!", c = c, size = 1.2 })
				S.anim(0.5, function(a)
					st.h = -6 * a * a
				end)
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.quintT or -10) < 3.2 then
				return
			end
			w.quintT = G.now()
			quintana(ps, item, w)
		end,
	}
end
