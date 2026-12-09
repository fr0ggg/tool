-- LOCOMOTIVA (stella F, colpo): davanti a te sbuca una piattaforma girevole di legno con sopra la
-- locomotiva. La piattaforma gira cigolando ("CIGOLIO...") finche' il muso punta il nemico, poi si blocca:
-- la corsia si accende a terra (l'avviso) e il fumaiolo sbuffa sempre piu' forte. "FIUUUU!": la
-- locomotiva parte a tutto vapore e travolge chi e' sulla corsia; in fondo frena e la caldaia sfiata un
-- grande anello di vapore bollente che spinge via chi le sta attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local STEAM = Color3.fromRGB(235, 235, 240)
	local FIRE = Color3.fromRGB(255, 120, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, FIRE)
			dir = S.dir(u, rec.ps.aim)
			local base = S.front(u, 7, rec.ps.aim)
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 11, 11), cf = CFrame.new(base + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2), color = WOOD, mat = "WoodPlanks", life = 6.5 })
			local rails = {}
			for i = 1, 2 do
				rails[i] = S.part({ size = Vector3.new(0.3, 0.3, 10), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 6.5 })
			end
			local loco = S.model(item, { height = 4 * math.clamp(item.size or 1, 0.8, 1.5) })
			S.remove(loco, 6.5)
			local ang = math.atan2(-dir.X, -dir.Z)
			local function put(a)
				local cf = CFrame.new(base + UP * 0.5) * CFrame.Angles(0, a, 0)
				S.place(loco, cf)
				for i = 1, 2 do
					rails[i].CFrame = cf * CFrame.new((i - 1.5) * 2, 0, 0)
				end
			end
			put(ang)
			S.fx("spawn", { pos = base, r = 6, c = WOOD })
			S.say(loco, "CIGOLIO...", WOOD, 1)
			local goalDir = dir
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 60)
					if e then
						goalDir = G.flatDir(base, G.pos(e))
					end
					local to = math.atan2(-goalDir.X, -goalDir.Z)
					local d = (to - ang + math.pi) % (math.pi * 2) - math.pi
					local from = ang
					S.anim(0.6, function(a)
						if loco.Parent then
							put(from + d * S.ease.inOut(a))
						end
					end)
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and loco.Parent) then
						return
					end
					for j = 1, 4 do
						S.warn(S.ground(base + goalDir * (j * 7)), 3.5, 0.75, c)
					end
					S.say(loco, "FIUUUU!", STEAM, 0.8)
					for j = 1, 3 do
						G.after(j * 0.2, function()
							if loco.Parent then
								S.show("smoke", S.cf(loco).Position + UP * 4.5, { c = STEAM, n = 2 + j })
							end
						end, "locomotiva sbuffo")
					end
				end },
				{ 1.65, function()
					if not (S.alive(rec) and u.alive and loco.Parent) then
						return
					end
					local seen = {}
					local start = base + UP * 0.5
					local last = start
					local cf0 = S.cf(loco) - S.cf(loco).Position
					S.show("label", base + UP * 6, { tx = "CIUF CIUF!", c = c })
					S.anim(0.6, function(a)
						if not loco.Parent then
							return
						end
						local p = start + goalDir * 30 * a
						S.place(loco, CFrame.new(p) * cf0)
						if u.alive then
							S.sweep(u, last, p, 3.5, 14 * k, { knock = 60, up = 15, fx = item.fx, bag = rec }, seen)
						end
						last = p
					end, function()
						if not (S.alive(rec) and u.alive and loco.Parent) then
							return
						end
						local stop = S.ground(last)
						S.show("sparkle", stop, { c = FIRE, n = 10 })
						S.warn(stop, 7, 0.6, STEAM)
						S.say(loco, "PSSSHHH!", STEAM, 0.8)
						G.after(0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("ring", stop + UP, { c = STEAM, r = 8, n = 2 })
							S.show("smoke", stop + UP * 2, { c = STEAM, n = 8 })
							S.hit(u, stop, 7, 6 * k, { knock = 70, fx = item.fx, bag = rec })
							S.fade(loco, 0.8)
						end, "locomotiva vapore")
					end)
				end },
				{ 5.5, function()
					S.fade(disc, 0.6)
					for i = 1, 2 do
						S.fade(rails[i], 0.6)
					end
				end },
			})
		end,
	}
end
