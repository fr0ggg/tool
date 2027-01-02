-- PACCIAMATURA (stella T, trap): le pozze di corteccia morbida dove si affonda e si cammina piano restano. In
-- piu' sotto il nemico si stende una PISTA DEL SALTO IN LUNGO: ai suoi piedi c'e' l'asse di battuta bianca che
-- trema caricandosi, "PRONTI...", e piu' in la' una buca soffice piena di trucioli di corteccia. "HOP!": l'asse
-- lo catapulta in aria e lui atterra di pancia nella pacciamatura, "SPROFF!", in uno spruzzo di trucioli che
-- lo lascia affondato e lento. Dal bordo si alza la bandierina bianca: "SALTO VALIDO!", "7 METRI E 40!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 75, 45)
	local CHIP = Color3.fromRGB(175, 120, 70)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local TAPE = Color3.fromRGB(250, 210, 60)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BARK
		local cC = item.colors[2] or CHIP
		local c = G.fxColor(item.fx, TAPE)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local Q = S.ground(P + d * 8)
		local L = 3.5
		local board = S.part({ size = Vector3.new(2.6, 0.4, 3.6), color = WHITE, mat = "Wood", life = L })
		local pit = S.part({ size = Vector3.new(6.5, 0.35, 7), color = cB, mat = "Ground", life = L, cf = S.face(Q + UP * 0.15, d) })
		local chips = {}
		for i = 1, 7 do
			local off = side * (math.random() * 5 - 2.5) + d * (math.random() * 5.5 - 2.75)
			chips[i] = S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.3, 1), color = (i % 2 == 0) and cC or cB:Lerp(cC, 0.5), mat = "Wood", life = L, cf = S.face(Q + off + UP * 0.45, side) * CFrame.Angles(0, i * 0.9, 0) })
		end
		local tape = S.part({ size = Vector3.new(0.3, 0.06, (Q - P).Magnitude), color = TAPE, life = L, cf = S.face(P:Lerp(Q, 0.5) + side * 3.6 + UP * 0.1, d) })
		local F = Q + side * 4 + d * 2.5
		local pole = S.part({ size = Vector3.new(0.2, 3.4, 0.2), color = WHITE, life = L, cf = CFrame.new(F + UP * 1.7) })
		local flag = S.part({ size = Vector3.new(0.08, 1, 1.4), color = WHITE, life = L, transp = 1 })
		-- tilt = asse che scatta su, wob = tremolio, flagUp = bandierina alzata
		local st = { tilt = 0, wob = 0, flagUp = 0, sink = 0 }
		S.loop(function(dt, t)
			if st.done or not board.Parent then
				return false
			end
			local hinge = P - d * 1.8 + UP * 0.2
			board.CFrame = S.face(hinge, d) * CFrame.Angles(st.tilt + math.sin(t * 45) * st.wob, 0, 0) * CFrame.new(0, 0, -1.8)
			pit.CFrame = S.face(Q + UP * (0.15 - st.sink), d)
			flag.Transparency = 1 - st.flagUp
			flag.CFrame = CFrame.new(F + UP * (1.4 + 1.6 * st.flagUp)) * CFrame.Angles(0, t * 2, 0) * CFrame.new(0, 0, -0.7)
			return true
		end, L)
		S.say(board, "PRONTI...", c, 0.6)
		S.warn(P, 3, 0.7, c)
		st.wob = 0.04
		S.seq({
			{ 0.7, function()
				st.wob = 0
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.tilt = 0.55 * a
				end, function()
					S.anim(0.3, function(a)
						st.tilt = 0.55 * (1 - a)
					end)
				end)
				S.show("label", P + UP * 5, { tx = "HOP!", c = WHITE, size = 1 })
				S.hit(u, P - d * 2, 3.6, 6 * k, { knock = 30, up = 26, fx = item.fx, bag = rec })
				S.warn(Q, 4, 0.8, c)
			end },
			{ 1.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.sink = 0.3 * a
				end)
				S.show("label", Q + UP * 5, { tx = "SPROFF!", c = cC, size = 1.2 })
				S.show("props", Q + UP, { c = cC, c2 = cB, n = 14, mode = "wedge" })
				S.show("smoke", Q + UP * 0.5, { c = cB, n = 5 })
				S.hit(u, Q, 4.2, 7 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 1.9, function()
				S.anim(0.25, function(a)
					st.flagUp = S.ease.back(a)
				end)
				S.say(pole, "SALTO VALIDO!", WHITE, 0.8)
			end },
			{ 2.35, function()
				S.show("label", P:Lerp(Q, 0.5) + side * 3.6 + UP * 3, { tx = "7 METRI E 40!", c = TAPE, size = 1 })
			end },
			{ 3.0, function()
				st.done = true
				for _, p in ipairs({ board, pit, tape, pole, flag }) do
					S.fade(p, 0.3)
				end
				for i = 1, #chips do
					S.fade(chips[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.7
			rec.expires = G.now() + 3.7
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "pacciamatura")
		end,
	}
end
