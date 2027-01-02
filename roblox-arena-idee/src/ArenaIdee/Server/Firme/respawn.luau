-- RESPAWN (stella E, potere): la cura normale resta. In piu' pianti una bandierina blu da
-- CHECKPOINT davanti a te: un cerchio di pixel si allarga (avviso) e la "zona protetta" spinge fuori i nemici vicini.
-- Per 10 s, se scendi sotto meta' vita, ti sbricioli in pixel e ricompari alla bandierina con un po' di
-- vita: "RESPAWN!". Ma i nemici la vedono: chi le resta accanto la abbatte ("BANDIERA GIU'!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 130, 255)
	local LIFE = 10

	local function plant(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BLUE)
		local fp = S.ground(G.pos(u) + S.dir(u, ps.aim) * 2)
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.25, 0.25), cf = CFrame.new(fp + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.new(1, 1, 1), mat = "Metal", life = LIFE + 1 })
		local flag = S.part({ size = Vector3.new(0.1, 1.4, 2.2), color = c, neon = true, life = LIFE + 1 })
		local tilt = 0
		local function draw(tt)
			local base = CFrame.new(fp) * CFrame.Angles(tilt, 0, 0)
			pole.CFrame = base * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			flag.CFrame = base * CFrame.new(0, 4.2, 1.15) * CFrame.Angles(0, math.sin(tt * 6) * 0.25, 0)
		end
		draw(0)
		S.say(pole, "CHECKPOINT!", c, 1)
		S.warn(fp, 12, 0.7, c)
		S.show("ring", fp, { c = c, r = 12, n = 2 })
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.show("props", fp + UP * 2, { c = c, n = 12, mode = "cube" })
			S.show("label", fp + UP * 6, { tx = "ZONA PROTETTA!", c = c })
			S.hit(u, fp, 12, 5 * k, { knock = 70, fx = item.fx, bag = bag })
		end, "respawn")
		local used, down, siege = false, false, 0
		S.loop(function(dt, tt)
			if tt > LIFE or used or down or not u.alive then
				if not down then
					S.fade(pole, 0.5)
					S.fade(flag, 0.5)
				end
				return false
			end
			draw(tt)
			-- i nemici possono abbatterla restandole accanto
			if tt > 1 and G.nearestEnemy(u.team, fp, 4) then
				siege = siege + dt
				flag.Color = (math.floor(tt * 8) % 2 == 0) and Color3.fromRGB(255, 80, 60) or c
				if siege > 1.2 then
					down = true
					S.say(pole, "BANDIERA GIU'!", Color3.fromRGB(255, 80, 60), 1)
					S.anim(0.4, function(a)
						tilt = a * 1.5
						draw(tt)
					end, function()
						S.fade(pole, 0.6)
						S.fade(flag, 0.6)
					end)
				end
			end
			local hp, mx = G.getHp(u)
			if tt > 0.8 and hp > 0 and hp < mx * 0.5 then
				used = true
				S.show("props", G.pos(u), { c = c, n = 14, mode = "cube" })
				S.show("glitch", u, { c = c, dur = 0.4 })
				local dest = fp + UP * 3
				local look = u.root.CFrame.LookVector
				u.root.CFrame = CFrame.lookAt(dest, dest + Vector3.new(look.X, 0, look.Z))
				G.heal(u, 25 * k, u)
				S.show("spot", fp, { c = c })
				S.show("label", fp + UP * 6, { tx = "RESPAWN!", c = c })
			end
			return true
		end, LIFE + 0.5)
	end

	return {
		route = "power",
		onUse = function(ps, item)
			plant(ps, item)
		end,
	}
end
