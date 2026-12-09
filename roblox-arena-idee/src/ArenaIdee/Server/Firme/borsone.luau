-- BORSONE (stella R, throw): il borsone pesantissimo che fa volare via resta. In piu' accanto al nemico ne
-- piomba uno gigante, "TUMP!", e la sua lunga TRACOLLA scatta su come un lazo: gli si stringe attorno,
-- "TRACOLLA!" (il cerchio e' l'avviso). Ma il borsone e' troppo pieno: "PESA TROPPO!", si ribalta e
-- rotola via, e con uno strattone si porta dietro anche lui, sbattendolo lontano: "...C'E' DENTRO DI TUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAP = Color3.fromRGB(30, 30, 32)
	local ZIP = Color3.fromRGB(200, 200, 205)
	local NR = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cG = item.colors[1] or Color3.fromRGB(40, 80, 50)
				local cN = item.colors[2] or STRAP
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 180, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local D = P + side * 4.5
				local L = 3.5
				local sz = math.clamp(item.size or 1, 0.8, 1.6)
				local body = S.part({ shape = "Cylinder", size = Vector3.new(5 * sz, 2.8 * sz, 2.8 * sz), color = cG, mat = "Fabric", life = L })
				local zip = S.part({ size = Vector3.new(4.4 * sz, 0.2, 0.3), color = ZIP, mat = "Metal", life = L })
				local hA = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = cN, life = L })
				local hB = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = cN, life = L })
				local strap = S.part({ size = Vector3.new(0.35, 0.15, 1), color = cN, mat = "Fabric", life = L })
				local ring = {}
				for i = 1, NR do
					ring[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cN, mat = "Fabric", transp = 1, life = L })
				end
				-- st.pos: centro del borsone; st.roll: quanto ha rotolato; st.r: raggio del lazo; st.loop: posizione del lazo
				local st = { pos = D + UP * 22, roll = 0, r = 0, loop = D }
				local R0 = 1.4 * sz
				S.loop(function()
					if not body.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, -st.roll)
					body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					zip.CFrame = cf * CFrame.new(0, R0, 0) * CFrame.Angles(0, math.pi / 2, 0)
					hA.CFrame = cf * CFrame.new(0, R0 + 0.4, -0.9)
					hB.CFrame = cf * CFrame.new(0, R0 + 0.4, 0.9)
					local from = st.pos + UP * 0.3
					local to = st.r > 0 and st.loop or from + UP * 0.5
					strap.Size = Vector3.new(0.35, 0.15, math.max(0.5, (to - from).Magnitude))
					strap.CFrame = CFrame.lookAt((from + to) / 2, to)
					for i = 1, NR do
						local a = i * 2 * math.pi / NR
						ring[i].Transparency = st.r > 0 and 0 or 1
						ring[i].Size = Vector3.new(0.35, 0.35, 2 * st.r * math.sin(math.pi / NR) + 0.3)
						ring[i].CFrame = CFrame.new(st.loop) * CFrame.Angles(0, a, 0) * CFrame.new(st.r * math.cos(math.pi / NR), 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.warn(D, 3, 0.6, c)
				S.warn(P, 3.5, 1.4, c)
				local top = st.pos
				S.anim(0.6, function(a)
					st.pos = top:Lerp(D + UP * R0, a * a)
				end, function()
					S.show("label", D + UP * 5, { tx = "TUMP!", c = cG, size = 1 })
					S.shake(D, 0.4)
					S.show("smoke", D, { c = Color3.fromRGB(200, 190, 170), n = 5 })
				end)
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TRACOLLA!", c = cN, size = 0.9 })
						local from = D + UP * 2
						S.anim(0.4, function(a)
							local to = (e and e.alive) and G.pos(e) or P + UP * 2
							st.loop = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 4
							st.r = 3 - 1.6 * a
						end)
					end },
					{ 1.15, function()
						S.show("bubble", D + UP * 4, { tx = "PESA TROPPO!", c = cG })
						S.anim(0.5, function(a)
							st.roll = math.sin(a * math.pi * 2) * 0.25
							if e and e.alive then
								st.loop = G.pos(e)
							end
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local n, list = S.hit(u, P, 3.5, 13 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
						for i = 1, #list do
							if list[i].u.alive then
								G.knock(list[i].u, side * 48 + UP * 14)
							end
						end
						S.show("label", P + UP * 6, { tx = "STRAPPO!", c = c, size = 1.2 })
						local from = st.pos
						S.anim(0.8, function(a)
							st.pos = from + side * (14 * a)
							st.roll = st.roll + 0.35
							st.loop = st.pos + side * (-3 + 2 * a) + UP
							st.r = 1.4 * (1 - a)
						end)
					end },
					{ 2.6, function()
						S.show("bubble", st.pos + UP * 4, { tx = "...C'E' DENTRO DI TUTTO!", c = cG })
						for _, p in ipairs({ body, zip, hA, hB, strap }) do
							S.fade(p, 0.6)
						end
					end },
				})
			end, "borsone")
		end,
	}
end
