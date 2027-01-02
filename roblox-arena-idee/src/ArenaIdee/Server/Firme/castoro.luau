-- CASTORO (stella E, costruzione): davanti a te spunta un castoro con tre tronchi a terra. Salta da
-- uno all'altro e li rosicchia ("CRIC CROC!") lanciandoli in pila: ecco la diga di sempre. Dietro la
-- diga, dalla tua parte, si allarga una pozza che rallenta chi ci entra. Quando la pozza e' piena l'acqua
-- trabocca ("TRABOCCA!", cerchi d'avviso davanti alla diga) e un'onda travolge chi c'e' davanti; e se
-- qualcuno rompe la diga, tutta l'acqua esce di colpo in un'onda ancora piu' forte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(130, 85, 45)
	local WATER = Color3.fromRGB(60, 140, 230)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cW = G.fxColor(item.fx, WATER)
			dir = S.dir(u, rec.ps.aim)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local dam = S.front(u, 7, rec.ps.aim)
			local bv = S.model(item, { height = 2 })
			S.remove(bv, 3.5)
			local bp = S.ground(dam - side * 3.5 - dir * 1.5)
			S.place(bv, S.face(bp, side))
			S.fx("poof", { pos = bp, r = 1.5, c = WOOD })
			S.say(bv, "CRIC CROC!", WOOD, 1)
			for i = 1, 3 do
				local lp = S.ground(dam + side * (i - 2) * 3 - dir * 2.5) + UP * 0.4
				local log = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = item.colors[1] or WOOD, mat = "Wood", life = 1.6,
					cf = S.face(lp, dir) * CFrame.Angles(0, math.pi / 2, 0) })
				G.after(0.1 + (i - 1) * 0.35, function()
					if not (bv.Parent and log.Parent) then
						return
					end
					S.fly(bv, S.cf(bv).Position, lp - UP * 0.4 - dir * 1, 0.2, 1.5)
					S.pose(bv, "Tail", CFrame.Angles(math.rad(-40), 0, 0), 0.15)
					S.show("props", lp, { c = WOOD, n = 5, mode = "wedge" })
					S.fly(log, lp, dam + UP * (0.5 + i * 0.7), 0.3, 3)
				end, "castoro tronco")
			end
			local damU
			local pc = S.ground(dam - dir * 4.5)
			local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = cW, transp = 0.4, life = 9, cf = CFrame.new(pc + UP * 0.12) * FLAT })
			local waved = false
			local function wave(power)
				local from = dam + dir * 1
				local slab = S.part({ size = Vector3.new(7, 2.2, 1.4), color = cW, transp = 0.25, life = 1 })
				local seen, last = {}, from
				S.show("label", dam + UP * 4, { tx = "SPLASH!", c = cW, size = 1.2 })
				S.anim(0.6, function(a)
					local p = from + dir * 13 * a + UP * (1.1 - a * 0.6)
					slab.CFrame = S.face(p, dir)
					if u.alive then
						S.sweep(u, last, p, 3.5, power * k, { knock = 30, slow = 1.5, fx = item.fx, bag = rec }, seen)
					end
					last = p
				end, function()
					S.fade(slab, 0.3)
					S.show("smoke", from + dir * 13, { c = cW, n = 5 })
				end)
			end
			local function warnPath(t)
				for j = 1, 3 do
					S.warn(S.ground(dam + dir * (j * 4 - 1)), 3.5, t, cW)
				end
			end
			G.after(1.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.base(u, item, { pos = dam }, rec.ps)
				S.say(dam + UP * 4, "DIGA!", WOOD, 0.8)
				local list = G.allies(u.team, dam, 8)
				for i = 1, #list do
					if list[i].u.isBuild then
						damU = list[i].u
					end
				end
				S.anim(1.2, function(a)
					if pond.Parent then
						pond.Size = Vector3.new(0.2, 0.1 + a * 9, 0.1 + a * 9)
						pond.CFrame = CFrame.new(pc + UP * 0.12) * FLAT
					end
				end)
				if bv.Parent then
					S.say(bv, "PIENA!", cW, 0.7)
					S.pose(bv, "Tail", CFrame.Angles(math.rad(50), 0, 0), 0.2)
				end
			end, "castoro diga")
			G.after(2.1, function()
				if S.alive(rec) and u.alive then
					S.say(dam + UP * 5, "TRABOCCA!", cW, 0.7)
					warnPath(0.7)
				end
			end, "castoro avviso")
			G.after(2.8, function()
				if S.alive(rec) and u.alive then
					wave(6)
				end
			end, "castoro onda")
			-- pozza che rallenta, e la diga rotta che libera l'onda grande
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive) or t > 8.5 then
					S.fade(pond, 0.5)
					return false
				end
				if t > 2.5 and math.floor(t * 4) ~= math.floor((t - dt) * 4) then
					local list = S.targets(u.team, pc, 4.5)
					for i = 1, #list do
						S.status(list[i].u, "slow", 0.6, 0.5, u)
					end
				end
				if damU and not damU.alive and not waved and t > 3.5 then
					waved = true
					S.say(dam + UP * 4, "CEDE!", cW, 0.6)
					warnPath(0.55)
					G.after(0.55, function()
						if S.alive(rec) and u.alive then
							pond.Transparency = 0.8
							wave(8)
						end
					end, "castoro diga rotta")
				end
				return true
			end, 9)
		end,
	}
end
