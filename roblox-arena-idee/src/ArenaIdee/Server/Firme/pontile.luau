-- PONTILE (stella P, build): il muro di assi e pali da porto resta, come sempre. In piu' verso il nemico il
-- pontile si allunga da solo, asse dopo asse, "TUC! TUC! TUC!", fin sotto i suoi piedi. Tra le assi sale
-- l'acqua e gorgoglia, "BLUB... BLUB..." (il cerchio e' l'avviso), e un PESCIONE arancione salta fuori dalle
-- fessure: "SPLASH!", lo spara in alto, fa un arco nel cielo con la coda che sbatte e si rituffa poco piu' in
-- la' in un'altra pozza: "SPLASH!". Prima di sparire saluta con la pinna: "BLUB!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 115, 70)
	local DARK = Color3.fromRGB(105, 70, 45)
	local FISH = Color3.fromRGB(255, 140, 40)
	local SEA = Color3.fromRGB(70, 160, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, SEA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local L = 4.2
				local parts = {}
				local function add(spec)
					spec.life = L
					local p = S.part(spec)
					parts[#parts + 1] = p
					return p
				end
				-- assi del pontile che arrivano una dopo l'altra, fino sotto il nemico
				local words = { "TUC!", "TUC!", "TUC!" }
				for i = 1, 6 do
					G.after(0.07 * i, function()
						if not S.alive(rec) then
							return
						end
						local q = S.ground(P - d * (7.5 - i * 1.4))
						add({ size = Vector3.new(4, 0.4, 1.2), color = (i % 2 == 0) and cW or cD, mat = "Wood", cf = CFrame.lookAt(q + UP * 0.3, q + UP * 0.3 + d) })
						if words[i] then
							S.show("label", q + UP * 2.5, { tx = words[i], c = cW, size = 0.5 })
						end
					end, "pontile asse")
				end
				local Q = S.ground(P + d * 6)
				local fishC = item.colors[3] or FISH
				local body = add({ shape = "Ball", size = Vector3.new(1.8, 2, 3.6), color = fishC, transp = 1 })
				local tail = add({ size = Vector3.new(0.3, 1.8, 1.4), color = fishC, transp = 1 })
				local fin = add({ size = Vector3.new(0.2, 1, 1), color = fishC, transp = 1 })
				local eye = add({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(20, 20, 30), transp = 1 })
				local st = { pos = P - UP * 3, pitch = 0, on = false }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local cf = S.face(st.pos, d) * CFrame.Angles(st.pitch, 0, 0)
					body.CFrame = cf
					tail.CFrame = cf * CFrame.new(0, 0, 2.2) * CFrame.Angles(0, math.sin(t * 25) * 0.5, 0)
					fin.CFrame = cf * CFrame.new(0, 1.2, 0.2)
					eye.CFrame = cf * CFrame.new(0.75, 0.3, -1.2)
					return S.alive(rec)
				end, L)
				local function pool(at)
					add({ shape = "Cylinder", size = Vector3.new(0.15, 6, 6), color = SEA, transp = 0.3, cf = CFrame.new(at + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				end
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						pool(P)
						S.say(P + UP * 4, "BLUB... BLUB...", SEA, 0.8)
						S.show("props", P + UP * 0.5, { mode = "ball", c = SEA, n = 6, r = 2, size = 0.3 })
						S.warn(P, 3.4, 0.9, c)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for _, p in ipairs({ body, tail, fin, eye }) do
							p.Transparency = 0
						end
						S.show("label", P + UP * 6, { tx = "SPLASH!", c = SEA, size = 1.2 })
						S.show("props", P + UP, { mode = "ball", c = SEA, n = 10, size = 0.4 })
						S.hit(u, P, 3.4, 7 * k, { knock = 6, up = 28, fx = item.fx, bag = rec })
						pool(Q)
						S.warn(Q, 3.4, 0.75, c)
						S.anim(0.75, function(a)
							st.pos = P:Lerp(Q, a) + UP * (-3 + 14 * math.sin(a * math.pi))
							st.pitch = 1.2 - 2.4 * a
						end)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "SPLASH!", c = SEA, size = 1.3 })
						S.show("props", Q + UP * 1, { mode = "ball", c = SEA, n = 10, size = 0.4 })
						S.hit(u, Q, 3.4, 6 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec })
						S.say(Q + UP * 2, "BLUB!", fishC, 0.6)
					end },
					{ 3.5, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.3)
						end
					end },
				})
			end, "pontile")
		end,
	}
end
