-- UOVO MARCIO (stella D, bomba): l'uovo verdognolo cade davanti a te e dondola. Dal guscio crepato
-- salgono tre "fili di puzza" verdi e ondulati, come dita, che strisciano nell'aria verso il nemico
-- piu' vicino ("UN PROFUMINO..."). Un cerchio verde si accende sotto di lui: i fili lo prendono per il
-- naso e lo trascinano in punta di piedi fino all'uovo ("SNIF SNIF..."). Li' il cerchio attorno
-- all'uovo lampeggia e "CRAC!": il guscio scoppia in una nuvola gialla. Chi c'e' dentro tossisce
-- ("COF!") e barcolla confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STINK = Color3.fromRGB(150, 200, 60)
	local YELLOW = Color3.fromRGB(230, 220, 70)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STINK)
		local R = (item.p and item.p.radius or 8) * 0.75
		local egg = S.model(item, { height = 1.6 * math.clamp(item.size or 1, 0.7, 1.6) })
		S.remove(egg, 6)
		local base = S.ground(spot)
		S.fly(egg, G.pos(u) + UP * 2, base + UP * 0.8, 0.45, 4)
		-- dondola
		S.anim(9, function(a)
			if egg.Parent then
				S.place(egg, CFrame.new(base + UP * 0.8) * CFrame.Angles(0, 0, math.sin(a * 60) * 0.25))
			end
		end)
		local fumes = {}
		for i = 1, 3 do
			fumes[i] = {}
			for j = 1, 4 do
				fumes[i][j] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, transp = 0.35, neon = true, life = 4 })
			end
		end
		local target
		local reach = 0
		S.seq({
			{ 0.5, function()
				S.say(egg, "UN PROFUMINO...", c, 1.2)
			end },
			{ 0.3, function()
				-- i fili di puzza crescono verso il nemico (lo sceglie dopo una breve entrata)
				target = u and u.alive and S.enemy(u, 40)
				local ang = 0
				S.loop(function(dt, t)
					if not (S.alive(rec) and egg.Parent) or t > 2.6 then
						for i = 1, 3 do
							for j = 1, 4 do
								S.remove(fumes[i][j])
							end
						end
						return false
					end
					ang = ang + dt * 8
					local goal = (target and target.alive) and (G.pos(target) + UP * 1.5) or (base + dir * 10 + UP * 2)
					reach = math.min(1, reach + dt * 0.9)
					for i = 1, 3 do
						for j = 1, 4 do
							local f = j / 4 * reach
							local p = (base + UP * 1.2):Lerp(goal, f)
							local wob = Vector3.new(math.cos(ang + i * 2 + j), math.sin(ang * 1.3 + j) * 0.6, math.sin(ang + i * 2 + j)) * (1 - f * 0.6)
							fumes[i][j].CFrame = CFrame.new(p + wob + UP * (i - 2) * 0.5)
						end
					end
					return true
				end, 3)
			end },
			{ 1.4, function()
				if target and target.alive then
					S.warn(S.ground(G.pos(target)), 2.5, 0.6, c)
				end
			end },
			-- presi per il naso: trascinati all'uovo
			{ 2.0, function()
				if not (S.alive(rec) and u and u.alive and target and target.alive) then
					return
				end
				local caught = S.targets(u.team, G.pos(target), 2.5)
				for i = 1, #caught do
					local o = caught[i].u
					S.show("label", o, { tx = "SNIF SNIF...", c = c })
					S.status(o, "charm", 1, 1, u)
					G.knock(o, G.flatDir(G.pos(o), base) * math.min(60, (G.pos(o) - base).Magnitude * 4) + UP * 12)
				end
				S.warn(base, R, 1, c)
			end },
			-- CRAC!: nuvola gialla
			{ 3.0, function()
				if not (S.alive(rec) and u and u.alive) then
					return
				end
				S.say(base + UP * 3, "CRAC!", YELLOW, 0.8)
				S.show("props", base + UP, { c = Color3.fromRGB(235, 235, 200), n = 8, mode = "wedge" })
				S.remove(egg)
				S.fx("cloud", { c = YELLOW, pos = base, r = R, time = 2.5 })
				S.hit(u, base, R, 10 * k, { fx = item.fx, knock = 15, bag = rec })
				for n = 1, 2 do
					G.after(n * 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local list = S.targets(u.team, base, R)
						for i = 1, #list do
							S.show("label", list[i].u, { tx = "COF!", c = YELLOW })
							S.hitOne(u, list[i].u, 3 * k, { knock = 5, bag = rec })
							S.status(list[i].u, "confuse", 1, 1, u)
						end
					end, "uovo marcio")
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, spot, dir or S.dir(u))
		end,
	}
end
