-- PONTILE (stella P, build): il muro di assi e pali da porto resta, come sempre. In piu' verso il nemico il
-- pontile si allunga da solo, asse dopo asse, "TUC! TUC! TUC!", e l'ultima asse, proprio sotto di lui, e'
-- tutta scricchiolante: "CRIIC... ASSE MOLLA!" (il cerchio e' l'avviso). Dal cielo cade una cassetta di
-- acciughe sull'altro capo, "TONF!", l'asse fa da altalena e il nemico vola in alto... e ricade di pancia in
-- una pozza d'acqua: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 115, 70)
	local DARK = Color3.fromRGB(105, 70, 45)
	local CRATE = Color3.fromRGB(200, 160, 95)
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
				local F = P - d * 4.5
				local N = P - d * 9
				local L = 4.2
				local parts = {}
				local function add(spec)
					spec.life = L
					local p = S.part(spec)
					parts[#parts + 1] = p
					return p
				end
				-- assi del pontile che arrivano una dopo l'altra
				local words = { "TUC!", "TUC!", "TUC!" }
				for i = 1, 4 do
					G.after(0.1 * i, function()
						if not S.alive(rec) then
							return
						end
						local q = N - d * (6 - i * 1.4)
						add({ size = Vector3.new(4, 0.4, 1.2), color = (i % 2 == 0) and cW or cD, mat = "Wood", cf = CFrame.lookAt(q + UP * 0.6, q + UP * 0.6 + d) })
						if words[i] then
							S.show("label", q + UP * 2.5, { tx = words[i], c = cW, size = 0.5 })
						end
					end, "pontile asse")
				end
				add({ shape = "Cylinder", size = Vector3.new(3.6, 1.5, 1.5), color = cD, mat = "Wood", cf = CFrame.lookAt(F + UP * 0.75, F + UP * 0.75 + d) * CFrame.Angles(0, math.pi / 2, 0) })
				local plank = add({ size = Vector3.new(3, 0.4, 10.5), color = cW, mat = "Wood" })
				local crate = add({ size = Vector3.new(2.4, 1.6, 1.8), color = CRATE, mat = "Wood", transp = 1 })
				local st = { tilt = -0.18, wob = 1, cy = 14 }
				S.loop(function(dt, t)
					if not plank.Parent then
						return false
					end
					local a = st.tilt + math.sin(t * 25) * 0.03 * st.wob
					local pc = CFrame.lookAt(F + UP * 1.7, F + UP * 1.7 + d) * CFrame.Angles(a, 0, 0)
					plank.CFrame = pc
					crate.CFrame = CFrame.lookAt(N + UP * st.cy, N + UP * st.cy + d)
					return S.alive(rec)
				end, L)
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 4, "CRIIC... ASSE MOLLA!", cW, 0.9)
						S.warn(P, 3.4, 1.0, c)
						crate.Transparency = 0
						S.show("label", N + UP * 16.5, { tx = "ACCIUGHE", c = CRATE, size = 0.6 })
					end },
					{ 1.3, function()
						S.anim(0.2, function(a)
							st.cy = 14 - 11.6 * a * a
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.anim(0.12, function(a)
							st.tilt = -0.18 + 0.55 * a
						end)
						S.show("label", N + UP * 5, { tx = "TONF!", c = CRATE, size = 1.1 })
						S.fx("thud", { pos = N, r = 3 })
						local _, list = S.hit(u, P - d * 1.5, 3.8, 6 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
						local victim = list and list[1] and list[1].u
						-- dove ricade: la pozza segue chi e' volato
						G.after(0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local Q = S.ground((victim and victim.alive) and G.pos(victim) or (P + d * 4))
							S.warn(Q, 3.6, 0.8, c)
							add({ shape = "Cylinder", size = Vector3.new(0.15, 6.5, 6.5), color = SEA, transp = 0.3, cf = CFrame.new(Q + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
							G.after(0.8, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", Q + UP * 5, { tx = "SPLASH!", c = SEA, size = 1.3 })
								S.show("props", Q + UP * 1, { mode = "ball", c = SEA, n = 10, size = 0.4 })
								S.hit(u, Q, 3.6, 7 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec })
							end, "pontile splash")
						end, "pontile pozza")
					end },
					{ 3.7, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.3)
						end
					end },
				})
			end, "pontile")
		end,
	}
end
