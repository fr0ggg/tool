-- FUMAROLA (stella K, trappola): i buchi che sbuffano zolfo restano. In piu' accanto al nemico si apre una
-- bocca fumante tra i cristalli gialli, e sul suo getto di vapore balla una PIETRA POMICE leggerissima: va su
-- e giu' come una pallina sul getto della fontanella, "HOP... HOP...". Poi il getto si piega verso il nemico
-- (il cerchio e' l'avviso) e gliela spara addosso: "POMICE!". E siccome e' leggera, rimbalza e ricade.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(235, 215, 70)
	local GREY = Color3.fromRGB(220, 220, 205)
	local ROCK = Color3.fromRGB(90, 85, 80)
	local PUMICE = Color3.fromRGB(215, 205, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, cY)
			local L = 3.4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local V = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 5.5)
				local vent = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.6, 2.6), color = ROCK, mat = "Slate", life = L,
					cf = CFrame.new(V - UP * 1) * CFrame.Angles(0, 0, math.pi / 2) })
				for i = 1, 3 do
					local a = i * 2.1
					S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.4, 0.7), color = cY, neon = true, life = L,
						cf = CFrame.new(V + Vector3.new(math.cos(a) * 1.6, 0.5, math.sin(a) * 1.6)) * CFrame.Angles(0, a, 0) })
				end
				local steam = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.3, 1.3), color = cG, transp = 0.4, life = L })
				local stone = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.5, 1.7), color = PUMICE, mat = "Slate", life = L })
				-- h = altezza del getto, lean = quanto si piega verso il nemico, sp = dove sta la pietra (nil = sul getto)
				local st = { h = 0, lean = 0, bob = 0, spin = 0 }
				local toP = G.flatDir(V, P)
				local function top()
					return V + (UP * math.cos(st.lean) + toP * math.sin(st.lean)) * st.h
				end
				S.loop(function(dt, t)
					if not stone.Parent then
						return false
					end
					local T = top()
					local bot = V + UP * 0.3
					steam.Size = Vector3.new(math.max(0.1, (T - bot).Magnitude), 1.3 + math.sin(t * 20) * 0.1, 1.3)
					local mid = (T + bot) / 2
					steam.CFrame = CFrame.lookAt(mid, mid + toP) * CFrame.Angles(-st.lean, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					st.spin = st.spin + dt * 3
					if not st.sp then
						stone.CFrame = CFrame.new(T + UP * (0.9 + st.bob)) * CFrame.Angles(st.spin, st.spin * 0.7, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					vent.CFrame = CFrame.new(V + UP * (0.6 * S.ease.back(a) - 0.6)) * CFrame.Angles(0, 0, math.pi / 2)
					st.h = 4 * a
				end)
				S.say(V + UP * 7, "FSSS...", cG, 0.5)
				-- la pietra balla sul getto
				S.anim(1.3, function(a)
					st.bob = math.abs(math.sin(a * math.pi * 3)) * 1.8
				end)
				for i = 1, 3 do
					G.after(0.35 + (i - 1) * 0.43, function()
						if S.alive(rec) then
							S.show("label", V + UP * (8 + i * 0.5), { tx = (i < 3) and "HOP..." or "HOP!", c = cY, size = 0.7 + i * 0.1 })
						end
					end, "fumarola hop")
				end
				S.seq({
					{ 1.2, function()
						if not S.alive(rec) then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						toP = G.flatDir(V, P)
						S.warn(P, 3.6, 0.85, c)
						S.say(V + UP * 8, "MIRA...", cY, 0.6)
						S.anim(0.6, function(a)
							st.lean = 0.7 * S.ease.inOut(a)
							st.h = 4 + a
						end)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.sp = true
						st.h = 7
						S.show("smoke", top(), { c = cG, n = 3 })
						S.fly(stone, stone.Position, P + UP * 0.8, 0.22, 1.5, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "POMICE!", c = cY, size = 1.3 })
							S.fx("pop", { c = PUMICE, pos = P + UP, r = 3.6 })
							S.hit(u, P, 3.6, 9 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
							local P2 = S.ground(P + toP * 3.5)
							S.warn(P2, 3, 0.6, c)
							S.fly(stone, stone.Position, P2 + UP * 0.8, 0.6, 5, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P2 + UP * 5, { tx = "LEGGERA LEGGERA!", c = PUMICE, size = 0.8 })
								S.hit(u, P2, 3, 4 * k, { knock = 8, up = 4, fx = item.fx, bag = rec })
								S.fade(stone, 0.4)
							end)
						end)
						S.anim(0.5, function(a)
							st.h = 7 * (1 - a)
						end)
					end },
					{ 3.1, function()
						S.fade(vent, 0.3)
						S.fade(steam, 0.3)
					end },
				})
			end, "fumarola")
		end,
	}
end
