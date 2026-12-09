-- PONTILE (stella P, build): il muro di assi e pali da porto resta, come sempre. In piu' verso il nemico il
-- pontile si allunga da solo, asse dopo asse, "TUC! TUC! TUC!", fin sotto i suoi piedi. Accanto si apre una
-- striscia di mare e arriva un piccolo TRAGHETTO rosso e bianco: "TUUU!". Accosta lungo il pontile e i
-- copertoni appesi alla fiancata lo urtano uno dopo l'altro mentre passa, "BOING! BOING! BOING!". Poi la
-- manovra finale: la fiancata si stringe contro il pontile e lo spinge via, "ATTRACCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 115, 70)
	local DARK = Color3.fromRGB(105, 70, 45)
	local SEA = Color3.fromRGB(70, 160, 230)
	local RED = Color3.fromRGB(215, 50, 45)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local TYRE = Color3.fromRGB(35, 35, 40)
	local FEND = { -2.6, 0, 2.6 }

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
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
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
				-- la striscia di mare dove passa il traghetto (e' anche l'avviso della corsia)
				local lane = P + side * 3.6
				add({ size = Vector3.new(4.6, 0.12, 24), color = SEA, transp = 0.35, cf = CFrame.lookAt(lane + d * 5 + UP * 0.08, lane + d * 6 + UP * 0.08) })
				-- il traghetto: va verso di te (prua verso -d), i copertoni sul fianco che guarda il nemico
				local hull = add({ size = Vector3.new(3.2, 1.6, 8), color = RED })
				local bow = add({ size = Vector3.new(2.26, 1.6, 2.26), color = RED })
				local deck = add({ size = Vector3.new(3.3, 0.3, 9), color = WHITE })
				local cabin = add({ size = Vector3.new(2.2, 1.4, 3), color = WHITE })
				local funnel = add({ shape = "Cylinder", size = Vector3.new(1.4, 0.9, 0.9), color = Color3.fromRGB(255, 200, 50) })
				local tyres = {}
				for i = 1, 3 do
					tyres[i] = add({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = TYRE })
				end
				local st = { x = 17, push = 0, bob = 1 }
				local prev = {}
				local function bump(i)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (4 + i * 0.6), { tx = "BOING!", c = WHITE, size = 0.6 + i * 0.15 })
					S.hit(u, P + side * 1.2, 3.2, 3 * k, { knock = 8, slow = 0.6, fx = item.fx, bag = rec })
				end
				S.loop(function(dt, t)
					if not hull.Parent then
						return false
					end
					local C = lane + d * st.x - side * st.push + UP * (1 + math.sin(t * 4) * 0.12 * st.bob)
					local cf = CFrame.lookAt(C, C - d) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.04 * st.bob)
					hull.CFrame = cf
					bow.CFrame = cf * CFrame.new(0, 0, -4) * CFrame.Angles(0, math.pi / 4, 0)
					deck.CFrame = cf * CFrame.new(0, 0.9, -0.3)
					cabin.CFrame = cf * CFrame.new(0, 1.75, 1)
					funnel.CFrame = cf * CFrame.new(0, 3.1, 1.6) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 3 do
						tyres[i].CFrame = cf * CFrame.new(1.75, -0.1, FEND[i])
						-- un copertone che passa davanti al nemico lo urta
						local z = st.x - FEND[i]
						if prev[i] and prev[i] > 0 and z <= 0 then
							bump(i)
						end
						prev[i] = z
					end
					return S.alive(rec)
				end, L)
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", lane + d * 12 + UP * 6, { tx = "TUUU!", c = WHITE, size = 1.2 })
						S.show("ring", lane + d * 12 + UP * 3, { c = WHITE, r = 3 })
						S.warn(P, 3.2, 1.75, c)
						-- accosta lungo il pontile, rallentando
						S.anim(1.5, function(a)
							st.x = 17 - 20.5 * S.ease.out(a)
						end)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(cabin, "MANOVRA DI ATTRACCO!", WHITE, 0.6)
						S.warn(P, 3.6, 0.85, c)
						S.anim(0.25, function(a)
							st.push = -0.8 * a
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.push = -0.8 + 2.4 * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "ATTRACCATO!", c = RED, size = 1.3 })
							S.show("props", P + UP * 1.5, { mode = "ball", c = SEA, c2 = WHITE, n = 10, size = 0.4 })
							S.shake(P, 0.4)
							S.hit(u, P + side * 1.5, 3.6, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.5, function()
						st.bob = 0
						for i = 1, #parts do
							S.fade(parts[i], 0.3)
						end
					end },
				})
			end, "pontile")
		end,
	}
end
