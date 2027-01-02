-- CARTONGESSO (stella Q, build): il muro di cartongesso tirato su in un attimo resta. In piu' attorno al
-- nemico spuntano dal pavimento quattro lastre bianche montate a croce su un palo: "PORTA GIREVOLE!" (il
-- cerchio e' l'avviso). Il muratore gentile la prova subito: "AVANTI!", "GIRA GIRA!", le ante girano
-- sempre piu' svelte e spingono il nemico in tondo, finche' "USCITA!" lo sputa fuori lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(236, 236, 228)
	local STEEL = Color3.fromRGB(160, 165, 172)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WHITE
				local cG = item.colors[2] or STEEL
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + side * 1.8
				local L = 3.6
				local post = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.6, 0.6), color = cG, mat = "Metal", life = L })
				local wings = {}
				for i = 1, 4 do
					wings[i] = S.part({ size = Vector3.new(3.6, 6, 0.35), color = cW, life = L })
				end
				local st = { y = -6.5, a = 0, w = 0 }
				S.loop(function(dt)
					if not post.Parent then
						return false
					end
					st.a = st.a + st.w * (dt or 0.03)
					local base = CFrame.new(Q + UP * (3 + st.y))
					post.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 4 do
						wings[i].CFrame = base * CFrame.Angles(0, st.a + i * math.pi / 2, 0) * CFrame.new(2.1, 0, 0)
					end
					return true
				end, L)
				S.anim(0.45, function(a)
					st.y = -6.5 * (1 - S.ease.out(a))
				end)
				S.show("label", Q + UP * 8, { tx = "PORTA GIREVOLE!", c = cW, size = 1 })
				S.warn(P, 4.2, 0.95, c)
				local function push(dmg, kn, up, stun)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.hit(u, Q, 5, dmg * k, { knock = kn, up = up, stun = stun, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.5, function()
						S.say(post, "AVANTI!", c, 0.6)
						S.anim(0.45, function(a)
							st.w = 6 * a
						end)
					end },
					{ 0.95, function()
						S.show("label", P + UP * 5, { tx = "GIRA!", c = cG, size = 0.8 })
						push(4, 8, 0, 0.3)
						S.warn(P, 4.5, 0.65, c)
					end },
					{ 1.25, function()
						S.say(post, "GIRA GIRA!", c, 0.6)
						st.w = 11
					end },
					{ 1.6, function()
						push(4, 8, 0, 0.3)
						S.warn(P, 5, 0.7, c)
						st.w = 16
					end },
					{ 2.3, function()
						S.show("label", P + UP * 6, { tx = "USCITA!", c = c, size = 1.3 })
						S.show("smoke", Q + UP, { c = cW, n = 8 })
						push(9, 38, 10, nil)
					end },
					{ 2.6, function()
						S.anim(0.6, function(a)
							st.w = 16 * (1 - a)
							st.y = -6.5 * a * a
						end)
						S.fade(post, 0.6)
						for i = 1, 4 do
							S.fade(wings[i], 0.6)
						end
					end },
				})
			end, "cartongesso")
		end,
	}
end
