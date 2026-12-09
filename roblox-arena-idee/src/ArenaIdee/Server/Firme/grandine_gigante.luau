-- GRANDINE A PALLE DA TENNIS (stella M, strike): i chicconi cadono dal cielo come sempre. In piu' sopra il
-- nemico arriva una nuvoletta che stringe un TUBO DI PALLINE da tennis nuovo: "PSSST!", il tappo salta via,
-- e la nuvola le versa giu' una alla volta, "TOC! TOC! TOC!" (ognuna col suo cerchio). Quando il tubo e'
-- vuoto lo butta via... e il tubo gli si infila in testa come un cappello: "CAPPELLO NUOVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(225, 235, 245)
	local TENNIS = Color3.fromRGB(215, 240, 70)
	local CAN = Color3.fromRGB(240, 240, 250)
	local RED = Color3.fromRGB(230, 60, 60)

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
			local k = S.mul(item)
			local cC = item.colors[2] or CLOUD
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 210, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.8
				local puffs = {}
				for i = 1, 3 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(4, 3, 4) * (i == 2 and 1.3 or 1), color = cC, mat = "SmoothPlastic", life = L })
				end
				local can = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.5, 1.5), color = CAN, mat = "Glass", transp = 0.2, life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = RED, life = L })
				-- C = dove sta la nuvola, tilt = il tubo che si inclina, onHead = dove cade il tubo-cappello
				local st = { C = P + UP * 14, tilt = 0.3, onHead = nil, fall = 0 }
				S.loop(function(dt, t)
					if not can.Parent then
						return false
					end
					for i = 1, 3 do
						local o = Vector3.new((i - 2) * 2.6, (i == 2) and 0.6 or 0, math.sin(t * 2 + i) * 0.4)
						puffs[i].CFrame = CFrame.new(st.C + o + UP * math.sin(t * 3 + i) * 0.2)
					end
					local cf
					if st.onHead then
						cf = CFrame.new(st.onHead + UP * (2.2 + 8 * (1 - st.fall))) * CFrame.Angles(0, 0, math.pi / 2)
					else
						cf = CFrame.new(st.C + Vector3.new(1.8, -2.2, 0)) * CFrame.Angles(0, 0, math.pi / 2 + math.pi * st.tilt)
					end
					can.CFrame = cf
					band.CFrame = cf
					return S.alive(rec)
				end, L)
				S.say(st.C + UP * 3, "PALLE NUOVE!", TENNIS, 0.7)
				local function target()
					local t = S.enemy(u, 60)
					return t, S.ground(t and G.pos(t) or P)
				end
				local function drop(at, n)
					local Q
					S.seq({
						{ at, function()
							local _, q = target()
							Q = q
							S.anim(0.25, function(a)
								st.C = st.C:Lerp(Q + UP * 14, a)
							end)
							S.warn(Q, 3, 0.55, c)
						end },
						{ at + 0.3, function()
							if not S.alive(rec) then
								return
							end
							st.tilt = 0.9
							local b = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = TENNIS, mat = "Fabric", life = 1.2 })
							S.fly(b, st.C + UP * -2, Q + UP * 0.8, 0.25, 0, function()
								S.fly(b, Q + UP * 0.8, Q + Vector3.new(math.random() * 4 - 2, 0.8, math.random() * 4 - 2), 0.4, 3)
								S.fade(b, 0.5)
							end)
						end },
						{ at + 0.56, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							st.tilt = 0.3
							S.show("label", Q + UP * 5, { tx = "TOC!", c = TENNIS, size = 0.9 + n * 0.1 })
							S.hit(u, Q, 3, 4 * k, { knock = 6, stun = 0.25, fx = item.fx, bag = rec })
						end },
					})
				end
				S.seq({
					{ 0.15, function()
						local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = RED, life = 1 })
						local top = st.C + Vector3.new(3.5, -1, 0)
						S.fly(lid, top, top + Vector3.new(4, -6, 2), 0.7, 4, nil, 3)
						S.say(top, "PSSST!", Color3.new(1, 1, 1), 0.5)
					end },
				})
				drop(0.3, 1)
				drop(0.95, 2)
				drop(1.6, 3)
				S.seq({
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local _, Q = target()
						S.say(st.C + UP * 3, "VUOTO!", TENNIS, 0.5)
						S.warn(Q, 3.2, 0.6, c)
						st.onHead = Q
						st.fall = 0
						S.anim(0.6, function(a)
							st.fall = a * a
						end)
					end },
					{ 2.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local tp = st.onHead or P
						S.show("label", tp + UP * 6, { tx = "CAPPELLO NUOVO!", c = RED, size = 1.1 })
						S.fx("thud", { pos = S.ground(tp), r = 2 })
						S.hit(u, S.ground(tp), 3.4, 7 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						for i = 1, 3 do
							S.fade(puffs[i], 0.4)
						end
						S.fade(can, 0.3)
						S.fade(band, 0.3)
					end },
				})
			end, "tubo palline")
		end,
	}
end
