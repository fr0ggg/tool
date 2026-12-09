-- SCARAFAGGIO VOLANTE (stella R, throw): lo scarafaggio lanciato vola dritto in faccia al nemico come sempre.
-- In piu' arriva un suo cugino PILOTA MALDESTRO con gli occhialoni da aviatore: a terra si accendono le luci
-- della pista fino al nemico, "TORRE, ATTERRO!"... e rimbalza sulla sua testa, "BOING!". "RIPROVO!": fa il
-- giro e rimbalza ancora. Al terzo tentativo scivola a pancia in su lungo la pista travolgendolo, "CRASH!",
-- agita le zampette per aria e annuncia fiero: "ATTERRAGGIO PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(120, 70, 35)
	local DARK = Color3.fromRGB(70, 40, 20)
	local LAMP = Color3.fromRGB(255, 220, 90)
	local GLASS = Color3.fromRGB(150, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BROWN
				local cD = item.colors[2] or DARK
				local c = G.fxColor(item.fx, LAMP)
				local L = 3.8
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- le luci della pista
				for i = 1, 4 do
					for s = -1, 1, 2 do
						local q = P - d * (12 - i * 3) + side * (s * 2.4) + UP * 0.2
						local lamp = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, transp = 1, life = L, cf = CFrame.new(q) })
						G.after(i * 0.08, function()
							lamp.Transparency = 0
						end, "scarafaggio luce")
					end
				end
				local bug = S.prop("bug", "cockroach", { cB, cD }, 1.4)
				S.remove(bug, L)
				local lens = {}
				for i = 1, 2 do
					lens[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = GLASS, mat = "Glass", transp = 0.2, life = L })
				end
				-- pos = dove vola, roll = quanto e' girato (pi = a pancia in su), wob = traballa
				local st = { pos = G.pos(u) + UP * 6 - side * 3, roll = 0, wob = 1, face = d }
				S.loop(function(dt, t)
					if not (bug.Parent and S.alive(rec)) then
						return false
					end
					local p = st.pos + side * math.sin(t * 9) * 0.4 * st.wob
					local cf = CFrame.lookAt(p, p + st.face) * CFrame.Angles(math.sin(t * 13) * 0.2 * st.wob, 0, st.roll + math.sin(t * 7) * 0.25 * st.wob)
					S.place(bug, cf)
					lens[1].CFrame = cf * CFrame.new(-0.25, 0.35, -0.75)
					lens[2].CFrame = cf * CFrame.new(0.25, 0.35, -0.75)
					return true
				end, L)
				S.say(bug, "TORRE, ATTERRO!", cB, 0.7)
				S.warn(P, 3, 0.7, c)
				-- un rimbalzo sulla testa del nemico
				local function bounce(t0, word, dmg, nextTo)
					local from = st.pos
					S.anim(t0, function(a)
						st.pos = from:Lerp(P + UP * 4, a * a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = word, c = cB, size = 1 })
						S.hit(u, P, 3, dmg * k, { knock = 6, fx = item.fx, bag = rec })
						local top = st.pos
						S.anim(0.55, function(a)
							st.pos = top:Lerp(nextTo, a) + UP * math.sin(a * math.pi) * 4
							st.face = G.flatDir(top, nextTo).Magnitude > 0.1 and G.flatDir(top, nextTo) or st.face
						end)
					end)
				end
				G.after(0.25, function()
					bounce(0.45, "BOING!", 3, P + side * 6 + UP * 5)
				end, "scarafaggio primo")
				G.after(1.2, function()
					if not S.alive(rec) then
						return
					end
					S.say(bug, "OPS! RIPROVO!", cB, 0.5)
					P = e.alive and S.ground(G.pos(e)) or P
					S.warn(P, 3, 0.6, c)
					st.face = d
					bounce(0.55, "BOING!!", 4, P - d * 9 + UP * 5)
				end, "scarafaggio secondo")
				-- terzo tentativo: scivolata a pancia in su lungo la pista
				G.after(2.05, function()
					if not S.alive(rec) then
						return
					end
					P = e.alive and S.ground(G.pos(e)) or P
					S.warn(P, 3.6, 0.6, c)
					S.say(bug, "TUTTO SOTTO CONTROLLO...", cB, 0.5)
					st.face = d
				end, "scarafaggio terzo")
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = st.pos
					local A = P - d * 4 + UP * 0.8
					local B = P + d * 5 + UP * 0.8
					S.anim(0.25, function(a)
						st.pos = from:Lerp(A, a)
						st.roll = math.pi * a
					end, function()
						local seen = {}
						local last = A
						S.anim(0.4, function(a)
							st.pos = A:Lerp(B, S.ease.out(a))
							if u.alive then
								S.sweep(u, last, st.pos, 2.4, 7 * k, { knock = 25, up = 6, stun = 0.6, fx = item.fx, bag = rec }, seen)
							end
							last = st.pos
						end)
						S.show("label", P + UP * 5, { tx = "CRASH!", c = cB, size = 1.3 })
						S.show("smoke", P + UP * 1, { c = Color3.fromRGB(200, 190, 170), n = 5 })
					end)
				end, "scarafaggio crash")
				G.after(3, function()
					st.wob = 2.5
					S.say(bug, "ATTERRAGGIO PERFETTO!", cB, 0.7)
				end, "scarafaggio fiero")
				G.after(3.4, function()
					S.fade(bug, 0.3)
					S.fade(lens[1], 0.3)
					S.fade(lens[2], 0.3)
				end, "scarafaggio via")
			end, "scarafaggio_volante")
		end,
	}
end
