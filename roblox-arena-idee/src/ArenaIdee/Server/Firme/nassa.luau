-- NASSA (stella P, build): la gabbia da pesca che si chiude sui nemici vicini resta, come sempre. In piu' sopra
-- il nemico scende appesa alla cima una seconda nassa col cartello "ESCA GRATIS!" (il cerchio e' l'avviso):
-- "CLACK!", gli cala addosso. Dentro pero' abita gia' un granchio brontolone: "OCCUPATO!", e "PIZZ! PIZZ!".
-- Poi la boa tira su la nassa, la gira e il granchio decide: "FUORI MISURA! RIBUTTALO!", e il nemico vola
-- via a testa in giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 120, 75)
	local BEIGE = Color3.fromRGB(225, 205, 160)
	local CRAB = Color3.fromRGB(235, 95, 55)
	local BUOY = Color3.fromRGB(240, 60, 50)
	local W, H = 4.4, 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cB = item.colors[2] or BEIGE
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local L = 4
				local parts = {}
				local offs = {}
				local function add(spec, off)
					spec.life = L
					local p = S.part(spec)
					parts[#parts + 1] = p
					offs[#offs + 1] = off
					return p
				end
				add({ size = Vector3.new(W, 0.3, W), color = cW, mat = "Wood" }, CFrame.new(0, H, 0))
				for i = 0, 3 do
					local a = i * math.pi / 2 + math.pi / 4
					local x, z = math.cos(a) * W * 0.68, math.sin(a) * W * 0.68
					add({ size = Vector3.new(0.35, H, 0.35), color = cW, mat = "Wood" }, CFrame.new(x, H / 2, z))
					add({ size = Vector3.new(W, 0.2, 0.2), color = cB, mat = "Fabric" }, CFrame.Angles(0, a + math.pi / 4, 0) * CFrame.new(0, H * 0.55, W / 2))
				end
				add({ size = Vector3.new(0.12, 14, 0.12), color = cB }, CFrame.new(0, H + 7, 0))
				add({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = BUOY }, CFrame.new(0, H + 2.2, 0))
				-- il granchio inquilino
				local crab = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.8, 1.2), color = CRAB, life = L })
				local claws = {
					S.part({ shape = "Ball", size = Vector3.new(0.7, 0.5, 0.7), color = CRAB, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.7, 0.5, 0.7), color = CRAB, life = L }),
				}
				local st = { y = 12, tip = 0, snap = 0, crab = false, sway = 1 }
				S.loop(function(dt, t)
					if not crab.Parent then
						return false
					end
					local base = CFrame.lookAt(P, P + d) * CFrame.new(0, st.y, 0) * CFrame.Angles(math.sin(t * 3) * 0.08 * st.sway, 0, st.tip)
					for i = 1, #parts do
						parts[i].CFrame = base * offs[i]
					end
					local cc = base * CFrame.new(1.2, st.crab and 0.5 or -50, 1.2)
					crab.CFrame = cc
					local sn = math.abs(math.sin(t * 14)) * st.snap
					claws[1].CFrame = cc * CFrame.new(-0.9, 0.2 + sn * 0.4, -0.6)
					claws[2].CFrame = cc * CFrame.new(0.9, 0.2 + sn * 0.4, -0.6)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 15, "ESCA GRATIS!", cB, 0.9)
				S.warn(P, 3.2, 0.9, c)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.y = 12 * (1 - a * a)
						end)
						st.sway = 0
						S.show("label", P + UP * 6, { tx = "CLACK!", c = cW, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.2, 4 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 1.2, function()
						st.crab = true
						st.snap = 1
						S.say(crab, "OCCUPATO!", CRAB, 0.7)
						S.warn(P, 3, 0.6, CRAB)
					end },
					{ 1.8, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 4, { tx = "PIZZ!", c = CRAB, size = 0.8 })
							S.hit(u, P, 3, 2.5 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
						end
					end },
					{ 2.1, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 4.6, { tx = "PIZZ!", c = CRAB, size = 0.9 })
							S.hit(u, P, 3, 2.5 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
							S.warn(P, 3.4, 0.75, c)
						end
					end },
					{ 2.3, function()
						st.snap = 0
						S.say(P + UP * 8, "TIRA SU!", BUOY, 0.6)
						S.anim(0.5, function(a)
							st.y = 3 * S.ease.out(a)
						end)
					end },
					{ 2.85, function()
						S.anim(0.25, function(a)
							st.tip = a * 2.2
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(crab, "FUORI MISURA! RIBUTTALO!", CRAB, 0.9)
						S.show("props", P + UP * 3, { mode = "ball", c = cB, n = 6, size = 0.3 })
						S.hit(u, P, 3.4, 7 * k, { knock = 26, up = 16, fx = item.fx, bag = rec })
					end },
					{ 3.5, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.3)
						end
						S.fade(crab, 0.3)
						S.fade(claws[1], 0.3)
						S.fade(claws[2], 0.3)
					end },
				})
			end, "nassa")
		end,
	}
end
