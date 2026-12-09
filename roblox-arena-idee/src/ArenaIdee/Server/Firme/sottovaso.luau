-- SOTTOVASO (stella Q, throw): il sottovaso lanciato come un frisbee resta. In piu' altri sei sottovasi volano
-- uno dopo l'altro accanto al nemico e si impilano, "TIN! TIN! TIN!", in una torre sempre piu' storta, con
-- l'acqua stagnante che trabocca. "TRABALLA..." (la striscia e il cerchio sono l'avviso): la torre crolla
-- addosso al nemico, "CRASH!", e l'acqua verdognola gli schizza tutto attorno, "SPLASH!", lasciandolo nel
-- pantano che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(195, 105, 65)
	local DARKCLAY = Color3.fromRGB(145, 75, 45)
	local POND = Color3.fromRGB(110, 150, 90)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CLAY
			local cD = item.colors[2] or DARKCLAY
			local c = G.fxColor(item.fx, POND)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 4
				local toP = -side
				local L = 3.5
				local dishes = {}
				-- st.lean = inclinazione della torre verso il nemico (radianti), st.n = sottovasi gia' arrivati
				local st = { lean = 0, n = 0, wob = 0 }
				local axis = Vector3.new(d.X, 0, d.Z)
				local function towerCF(i)
					local h = 0.4 + (i - 1) * 1.15
					local rot = CFrame.fromAxisAngle(axis, -(st.lean + st.wob))
					local off = rot * (UP * h)
					return CFrame.new(B + off) * rot * CFrame.Angles(0, 0, math.pi / 2)
				end
				for i = 1, N do
					local dsh = {
						plate = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.2, 3.2), color = (i % 2 == 0) and cD or cC, mat = "Slate", life = L }),
						water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.6, 2.6), color = POND, transp = 0.2, life = L }),
						home = false,
					}
					dsh.plate.CFrame = CFrame.new(G.pos(u) + UP * -20)
					dsh.water.CFrame = dsh.plate.CFrame
					dishes[i] = dsh
				end
				S.loop(function()
					if not dishes[1].plate.Parent then
						return false
					end
					for i = 1, N do
						local dsh = dishes[i]
						if dsh.home then
							local cf = towerCF(i)
							dsh.plate.CFrame = cf
							dsh.water.CFrame = cf * CFrame.new(0.2, 0, 0)
						end
					end
					return S.alive(rec)
				end, L)
				for i = 1, N do
					G.after((i - 1) * 0.13, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local dsh = dishes[i]
						local from = G.pos(u) + UP * 2
						local to = towerCF(i).Position
						S.anim(0.3, function(a)
							local q = from:Lerp(to, a) + UP * (6 * a * (1 - a))
							dsh.plate.CFrame = CFrame.new(q) * CFrame.Angles(0, a * 20, math.pi / 2)
							dsh.water.CFrame = dsh.plate.CFrame
						end, function()
							dsh.home = true
							st.n = i
							S.show("label", to + side * 1.5 + UP, { tx = "TIN!", c = cD, size = 0.5 })
						end)
					end, "sottovaso tin")
				end
				S.seq({
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(B + UP * 9, "TRABALLA...", cC, 0.8)
						local lane = S.part({ size = Vector3.new(3.4, 0.1, 8), color = c, neon = true, transp = 0.55, life = 1 })
						lane.CFrame = CFrame.lookAt(B + toP * 4 + UP * 0.08, P + toP * 2 + UP * 0.08)
						S.warn(P, 3.6, 0.95, c)
						S.anim(0.85, function(a)
							st.wob = math.sin(a * 22) * 0.12 * (0.4 + a)
							st.lean = 0.15 * a
						end)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.anim(0.25, function(a)
							st.lean = 0.15 + (math.pi / 2 - 0.25) * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "CRASH!", c = cD, size = 1.2 })
							S.show("props", P + UP, { mode = "wedge", c = cC, n = 8, size = 0.45 })
							S.hit(u, P, 3.6, 8 * k, { stun = 0.6, knock = 5, fx = item.fx, bag = rec })
							local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 8, 8), color = POND, transp = 0.3, life = 1.4 })
							puddle.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
							G.after(0.9, function()
								S.fade(puddle, 0.4)
							end, "sottovaso pantano")
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLASH!", c = POND, size = 1 })
						S.show("props", P + UP * 2, { mode = "ball", c = POND, n = 10, size = 0.35 })
						S.hit(u, P, 4, 2 * k, { slow = 2, knock = 1, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, N do
							S.fade(dishes[i].plate, 0.3)
							S.fade(dishes[i].water, 0.3)
						end
					end },
				})
			end, "sottovaso")
		end,
	}
end
