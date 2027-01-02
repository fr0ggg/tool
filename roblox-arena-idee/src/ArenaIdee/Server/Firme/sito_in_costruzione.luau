-- SITO IN COSTRUZIONE (stella O, build): la rampa dei lavori in corso resta. In piu' accanto a te si pianta
-- il cartello giallo e nero "PAGINA IN COSTRUZIONE" con l'omino disegnato sopra. L'omino salta fuori dal
-- cartello col martello, "TOC TOC!", e lancia tre blocchi a strisce che si incastrano attorno al nemico
-- (il cerchio e' l'avviso). Poi dal cielo cala la barra del TITOLO che chiude la pagina proprio su di lui:
-- "PAGINA PRONTA!". L'omino torna di corsa nel cartello: "TORNATE PRESTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local SKIN = Color3.fromRGB(255, 160, 60)
	local TITLE = Color3.fromRGB(70, 140, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cK = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, cY)
			local L = 4
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local Sg = S.ground(G.pos(u)) + side * 4.5
			local scf = CFrame.lookAt(Sg, Sg + dir)
			S.part({ size = Vector3.new(0.4, 3, 0.4), color = cK, life = L, cf = scf * CFrame.new(0, 1.5, 0) })
			S.part({ size = Vector3.new(5.4, 3.8, 0.25), color = cK, life = L, cf = scf * CFrame.new(0, 4.6, 0.05) })
			local board = S.part({ size = Vector3.new(5, 3.4, 0.3), color = cY, life = L, cf = scf * CFrame.new(0, 4.6, 0) })
			local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = SKIN, life = L })
			local body = S.part({ size = Vector3.new(0.8, 1.3, 0.5), color = cK, life = L })
			local hammer = S.part({ size = Vector3.new(0.9, 0.5, 0.5), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = L })
			local bricks = {}
			for i = 1, 3 do
				bricks[i] = S.part({ size = Vector3.new(2.6, 2.6, 1.2), color = (i == 2) and cK or cY, life = L, cf = scf * CFrame.new(0, -5, 0) })
			end
			local title = S.part({ size = Vector3.new(8, 1.2, 7), color = TITLE, life = L, cf = CFrame.new(Sg + UP * 60) })
			local st = { pos = (scf * CFrame.new(0, 4, -0.3)).Position, swing = 0, face = dir }
			S.loop(function(dt, t)
				if not head.Parent then
					return false
				end
				local cf = CFrame.lookAt(st.pos, st.pos + st.face)
				body.CFrame = cf * CFrame.new(0, 0.65, 0)
				head.CFrame = cf * CFrame.new(0, 1.8, 0)
				local a = math.sin(t * 16) * 1.2 * st.swing
				hammer.CFrame = cf * CFrame.new(0.7, 1.2, 0) * CFrame.Angles(a, 0, 0) * CFrame.new(0, 0.6, -0.4)
				return true
			end, L)
			S.say(board, "PAGINA IN COSTRUZIONE", cK, 0.9)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local W = Sg + dir * 2
				local d = G.flatDir(W, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(W, a) + UP * math.sin(a * math.pi) * 2
				end, function()
					st.face = d
					st.swing = 1
					S.say(head, "TOC TOC!", cY, 0.6)
				end)
				S.warn(P, 4, 1.9, c)
				local spots = { P - sd * 3, P + d * 3, P + sd * 3 }
				for i = 1, 3 do
					G.after(0.45 + i * 0.15, function()
						local b = bricks[i]
						if not b.Parent then
							return
						end
						local goal = spots[i] + UP * 1.3
						S.anim(0.45, function(a)
							local p = (W + UP * 1.5):Lerp(goal, a) + UP * math.sin(a * math.pi) * 5
							b.CFrame = CFrame.lookAt(p, p + (P - spots[i])) * CFrame.Angles(0, 0, (1 - a) * 6)
						end, function()
							S.fx("thud", { pos = spots[i], r = 1.5 })
						end)
					end, "mattone pagina")
				end
				S.seq({
					{ 1.3, function()
						st.swing = 0
						S.say(P + UP * 9, "TITOLO", TITLE, 0.6)
						S.anim(0.6, function(a)
							title.CFrame = CFrame.lookAt(P + UP * (3.2 + 16 * (1 - a * a)), P + UP * 3.2 + d)
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PAGINA PRONTA!", c = TITLE, size = 1.3 })
						S.show("confetti", P + UP * 4, { c = cY, c2 = TITLE, n = 14 })
						S.shake(P, 0.6)
						S.hit(u, P, 4, 10 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						S.say(head, "TORNATE PRESTO!", cY, 0.8)
						local p0 = st.pos
						S.anim(0.4, function(a)
							st.pos = p0:Lerp(from, a) + UP * math.sin(a * math.pi) * 2
						end)
					end },
					{ 3.2, function()
						for i = 1, 3 do
							S.fade(bricks[i], 0.4)
						end
						S.fade(title, 0.4)
					end },
				})
			end, "sito in costruzione")
		end,
	}
end
