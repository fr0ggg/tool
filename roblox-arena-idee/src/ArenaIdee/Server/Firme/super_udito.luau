-- SUPER UDITO (stella Q, strike): i colpi che seguono i nemici restano. In piu' accanto a te spunta un
-- enorme CORNETTO ACUSTICO d'ottone, quello di una volta, che si gira verso il nemico: "ZITTI... ASCOLTO!".
-- Ogni passo del nemico lascia per terra un'impronta luminosa ("TAP!", il cerchio e' l'avviso) e poco dopo
-- quell'impronta fa "PING!". Al terzo passo il cornetto fa una giravolta e gli rimanda tutto il rumore
-- raccolto in un colpo solo: "TI HO SENTITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(215, 165, 60)
	local RED = Color3.fromRGB(230, 50, 60)
	local GLOW = Color3.fromRGB(255, 120, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = BRASS
			local cR = item.colors[1] or RED
			local c = G.fxColor(item.fx, GLOW)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local last = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local function target()
					if e and e.alive then
						last = S.ground(G.pos(e))
					end
					return last
				end
				-- il cornetto: tubo e campana che si allarga (asse X dei cilindri = direzione)
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.4, 0.4), color = cB, mat = "Metal", life = 3.6 })
				local bell = {}
				for i = 1, 3 do
					bell[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.8 + i * 0.7, 0.8 + i * 0.7), color = (i == 3) and cR or cB, mat = "Metal", life = 3.6 })
				end
				local st = { flip = 0 }
				local mouth = G.pos(u)
				S.loop(function()
					if not (tube.Parent and u.alive) then
						return false
					end
					local me = G.pos(u)
					local d = G.flatDir(me, last)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					local B = me + side * 2.2 + UP * 2.4
					local cf = CFrame.lookAt(B, B + d) * CFrame.Angles(0, math.pi / 2 + st.flip * math.pi * 2, 0)
					tube.CFrame = cf
					for i = 1, 3 do
						bell[i].CFrame = cf * CFrame.new(1.3 + i * 0.45, 0, 0)
					end
					mouth = (cf * CFrame.new(2.8, 0, 0)).Position
					return S.alive(rec)
				end, 3.6)
				S.say(u.model, "ZITTI... ASCOLTO!", cR, 0.9)
				-- tre passi: impronta, avviso, PING
				for i = 1, 3 do
					G.after(0.1 + (i - 1) * 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = target()
						local fd = G.flatDir(G.pos(u), Q)
						if fd.Magnitude < 0.1 then
							fd = dir
						end
						local fs = Vector3.new(-fd.Z, 0, fd.X)
						local off = (i % 2 == 0) and 0.5 or -0.5
						local fp = S.part({ shape = "Ball", size = Vector3.new(1, 0.15, 1.6), color = c, neon = true, life = 1.2, cf = S.face(Q + fs * off + UP * 0.1, fd) })
						local toe = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.15, 0.6), color = c, neon = true, life = 1.2, cf = S.face(Q + fs * off + fd * 1.1 + UP * 0.1, fd) })
						S.show("label", Q + UP * 4, { tx = "TAP!", c = cR, size = 0.8 })
						S.warn(Q, 3, 0.6, c)
						S.fx("line", { c = c, from = Q + UP * 2, to = mouth, w = 0.15 })
						G.after(0.6, function()
							S.fade(fp, 0.3)
							S.fade(toe, 0.3)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("ring", Q + UP * 0.5, { c = c, r = 3, dur = 0.4 })
							S.show("label", Q + UP * 5, { tx = "PING!", c = c, size = 0.9 })
							S.hit(u, Q, 3, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
						end, "udito ping")
					end, "udito passo")
				end
				-- il cornetto fa una giravolta e rimanda tutto il rumore
				local F
				S.seq({
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						F = target()
						S.warn(F, 5, 0.7, c)
						S.say(tube, "TROPPO RUMORE!", cB, 0.6)
						S.anim(0.3, function(a)
							st.flip = S.ease.inOut(a)
						end)
					end },
					{ 2.4, function()
						if not (F and S.alive(rec) and u.alive) then
							return
						end
						S.fx("line", { big = true, c = cR, from = mouth, to = F + UP * 2, w = 1.2 })
						S.fx("blast", { c = c, pos = F + UP, r = 5 })
						S.show("label", F + UP * 7, { tx = "TI HO SENTITO!", c = cR, size = 1.2 })
						S.show("glyphs", F + UP * 3, { tx = "!", c = cR, n = 5 })
						S.shake(F, 0.5)
						S.hit(u, F, 5, 8 * k, { knock = 30, up = 8, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.fade(tube, 0.4)
						for i = 1, 3 do
							S.fade(bell[i], 0.4)
						end
					end },
				})
			end, "super udito")
		end,
	}
end
