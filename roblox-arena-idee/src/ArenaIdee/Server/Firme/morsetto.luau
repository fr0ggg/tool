-- MORSETTO A C (stella N, trap): la trappola che stringe il piede resta. In piu' sopra il nemico cala un
-- MORSETTO A C gigante, in piedi: la ganascia di sotto gli scivola sotto i piedi e la vite di sopra comincia
-- a girare (il cerchio e' l'avviso). "CRIC... CRIC...": il piattello scende e lo schiaccia piatto come
-- un'asse da incollare. Ma la vite gira troppo: "TROPPO STRETTO!", la C trema e si piega, e "SBOING!"
-- scatta come una molla e lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(240, 130, 30)
	local BLACK = Color3.fromRGB(40, 40, 45)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local H = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			warn("[ArenaIdee] DBG start", u ~= nil, u and u.alive, u and u.root ~= nil)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cB = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55); warn("[ArenaIdee] DBG enemy", e ~= nil, rec.item.id)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local st = { y = 14, pad = 8, rot = 0, wob = 0, flick = 0, spin = 0 }
				local spine = S.part({ size = Vector3.new(1.2, H + 1.2, 1.2), color = cO, mat = "Metal", life = L })
				local low = S.part({ size = Vector3.new(1.2, 0.8, 3.8), color = cO, mat = "Metal", life = L })
				local top = S.part({ size = Vector3.new(1.2, 1, 4.6), color = cO, mat = "Metal", life = L })
				local screw = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.6, 0.6), color = STEEL, mat = "Metal", life = L })
				local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = cB, life = L })
				local hnd = S.part({ size = Vector3.new(4, 0.4, 0.4), color = cB, life = L })
				S.loop(function(dt, t)
					if not spine.Parent then
						return false
					end
					local wob = Vector3.new(-d.Z, 0, d.X) * (math.sin(t * 45) * 0.35 * st.wob)
					local O = P + UP * st.y + wob
					local root = S.face(O + d * 3, d) * CFrame.Angles(0, st.spin, 0)
					local bend = CFrame.Angles(-0.12 * st.wob * math.abs(math.sin(t * 20)), 0, 0)
					spine.CFrame = root * CFrame.new(0, H / 2, 0)
					low.CFrame = root * CFrame.new(0, 0.4, 0) * CFrame.Angles(-st.flick, 0, 0) * CFrame.new(0, 0, 1.9)
					top.CFrame = root * CFrame.new(0, H, 0) * bend * CFrame.new(0, 0, 2.3)
					local axis = root * CFrame.new(0, 0, 3)
					pad.CFrame = axis * CFrame.new(0, st.pad, 0) * VERT
					screw.CFrame = axis * CFrame.new(0, st.pad + 2.6, 0) * VERT
					hnd.CFrame = axis * CFrame.new(0, st.pad + 5.1, 0) * CFrame.Angles(0, st.rot, 0)
					return S.alive(rec)
				end, L)
				-- cala dall'alto
				S.warn(P, 4, 1.25, c)
				S.anim(0.4, function(a)
					st.y = 14 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 4 })
					S.say(P + UP * (H + 3), "FERMO LI'!", c, 0.6)
				end)
				-- la vite gira e scende
				G.after(0.5, function()
					if not S.alive(rec) then
						return
					end
					S.anim(0.95, function(a)
						st.pad = 8 - 4.8 * a
						st.rot = a * 12
					end)
				end, "morsetto vite")
				for n = 1, 2 do
					G.after(0.55 + (n - 1) * 0.45, function()
						if S.alive(rec) then
							S.say(P + UP * (H + 4) + d * 2, "CRIC...", STEEL, 0.4)
						end
					end, "morsetto cric")
				end
				G.after(1.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "SCHIACCIATO!", c = c, size = 1.1 })
					S.shake(P, 1)
					warn("[ArenaIdee] DBG schiaccia", P, e and G.pos(e), G.pos(u)); local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "shrink", 1.6, 1, u)
					end
				end, "morsetto schiaccia")
				-- troppo stretto: la C trema
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.wob = 1
					S.say(P + UP * (H + 3), "TROPPO STRETTO!", c, 0.7)
					S.warn(P, 4.5, 0.6, c)
					S.anim(0.55, function(a)
						st.rot = 12 + a * 4
						st.pad = 3.2 - 0.3 * a
					end)
				end, "morsetto trema")
				G.after(2.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.wob = 0
					S.show("label", P + UP * 8, { tx = "SBOING!", c = c, size = 1.3 })
					S.fx("pop", { c = c, pos = P + UP * 2, r = 4 })
					S.hit(u, P, 4.5, 8 * k, { knock = 12, up = 36, fx = item.fx, bag = rec })
					S.anim(0.15, function(a)
						st.flick = 1.3 * a
						st.pad = 2.9 + 6 * a
					end)
					S.anim(0.6, function(a)
						st.y = 10 * a
						st.spin = a * 8
					end)
					S.fade(spine, 0.6)
					S.fade(low, 0.6)
					S.fade(top, 0.6)
					S.fade(screw, 0.6)
					S.fade(pad, 0.6)
					S.fade(hnd, 0.6)
				end, "morsetto sboing")
			end, "morsetto")
		end,
	}
end
