-- ALIENO (stella A): un disco volante scende fra luci e nebbia, l'alieno cala nel raggio e saluta
-- (cinematica); il disco riparte. In battaglia:
--  - RAGGIO RIMPICCIOLENTE: mirino verde e cerchio (0,6 s), poi il raggio: chi prende diventa
--    minuscolo, con la vocina;
--  - BARATTOLO: se c'e' un nemico rimpicciolito, l'alieno tira fuori un barattolo, lo porta sopra
--    di lui (cerchio 0,7 s) e lo cala giu': il piccoletto resta chiuso dentro per un po'.
return function(G, S)
	local GREEN = Color3.fromRGB(120, 255, 120)
	local METAL = Color3.fromRGB(170, 180, 195)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		return t
	end

	local function handPos(me)
		local h = math.clamp(me.height or 4, 2, 10)
		return me.pos + UP * (h * 0.6) + me.facing * 1.2
	end

	-- RAGGIO RIMPICCIOLENTE
	local function ray(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local tp = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, tp)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
		S.fx("line", { c = c, from = handPos(me), to = tp + UP, w = 0.2 })
		S.warn(tp, 3.5, 0.6, c)
		S.say(me.model, "BZZ-ZIP!", c, 0.6)
		S.seq({
			{ 0.6, function()
				if not (me.alive and me.model and me.model.Parent and S.alive(rec)) then
					return
				end
				local from = handPos(me)
				S.fx("bolt", { c = c, from = from, to = tp + UP })
				S.fx("beamhit", { c = c, pos = tp + UP })
				local _, list = S.hit(me, tp + UP, 3.5, 4 * k, { fx = fxOf(item), knock = 0, bag = rec })
				rec.shrunk = rec.shrunk or {}
				for i = 1, #(list or {}) do
					local o = list[i].u
					S.status(o, "shrink", 5, 0.6, me)
					rec.shrunk[o] = G.now() + 5
					S.say(G.pos(o) + UP * 2, "ehi... che vocina!", Color3.fromRGB(255, 255, 200), 1.2)
				end
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
			end },
		})
		return true
	end

	-- BARATTOLO
	local function jar(me, o, rec)
		local item = rec.item
		local k = S.mul(item)
		local tp = S.ground(G.pos(o))
		me.facing = G.flatDir(me.pos, tp)
		local from = handPos(me) + UP
		local body = S.part({ size = Vector3.new(2.8, 2.6, 2.6), shape = "Cylinder", color = GLASS, mat = "Glass", transp = 0.55, life = 4 })
		local lid = S.part({ size = Vector3.new(0.45, 2.8, 2.8), shape = "Cylinder", color = Color3.fromRGB(220, 60, 60), mat = "Metal", life = 4 })
		local function put(p)
			body.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
			lid.CFrame = CFrame.new(p + UP * 1.6) * CFrame.Angles(0, 0, math.pi / 2)
		end
		put(from)
		S.fx("poof", { c = GREEN, pos = from, r = 2 })
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.25)
		S.say(me.model, "NEL BARATTOLO!", GREEN, 0.8)
		S.warn(tp, 2.6, 0.7, GREEN)
		local above = tp + UP * 6
		S.anim(0.45, function(a)
			if body.Parent then
				put(from:Lerp(above, S.ease.out(a)) + UP * (3 * a * (1 - a)))
			end
		end)
		S.seq({
			{ 0.7, function()
				if not (body.Parent and me.alive and S.alive(rec)) then
					S.remove(body)
					S.remove(lid)
					return
				end
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				local _, list = S.hit(me, tp + UP, 2.6, 8 * k, { fx = fxOf(item), knock = 0, bag = rec })
				local caught = list and list[1] and list[1].u
				if not caught then
					put(tp + UP * 1.4)
					S.fx("pop", { c = GLASS, pos = tp + UP, r = 2.5 })
					S.say(tp + UP * 3, "CLINK! MANCATO", GLASS, 0.8)
					S.fade(body, 0.3)
					S.fade(lid, 0.3)
					return
				end
				for i = 1, #list do
					S.status(list[i].u, "stun", 1.5, 1, me)
				end
				rec.shrunk[caught] = nil
				S.say(G.pos(caught) + UP * 3, "fatemi uscire!", Color3.fromRGB(255, 255, 200), 1.4)
				S.anim(1.5, function()
					if body.Parent and caught.alive then
						put(S.ground(G.pos(caught)) + UP * 1.4)
					end
				end, function()
					if lid.Parent then
						local lp = lid.Position
						S.fly(lid, lp, lp + UP * 4 + me.facing * 2, 0.4, 2, function()
							S.fade(lid, 0.2)
						end, 2)
						S.fade(body, 0.5)
						S.say(lp, "POP!", GLASS, 0.6)
					end
				end)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local me = rec.units[1]
			rec.life = 11
			rec.expires = G.now() + 11
			if not (u and me and me.model) then
				return
			end
			local p = me.pos
			local h = math.clamp(me.height or 4, 2, 10)
			local toCam = G.flatDir(p, G.pos(u))
			local side = Vector3.new(-toCam.Z, 0, toCam.X)
			local hoverY = h + 4
			-- il disco volante: piatto, cupola, anello di luci, raggio
			local disc = S.part({ size = Vector3.new(0.7, 8, 8), shape = "Cylinder", color = METAL, mat = "Metal", life = 3.6 })
			local dome = S.part({ size = Vector3.new(3.4, 2.6, 3.4), shape = "Ball", color = GLASS, mat = "Glass", transp = 0.35, life = 3.6 })
			local ring = S.part({ size = Vector3.new(0.3, 8.6, 8.6), shape = "Cylinder", color = GREEN, neon = true, transp = 0.2, life = 3.6 })
			local beam = S.part({ size = Vector3.new(hoverY, 3.4, 3.4), shape = "Cylinder", color = GREEN, neon = true, transp = 1, life = 3.6 })
			local ship = p + UP * 40
			S.fx("cloud", { c = Color3.fromRGB(200, 240, 210), pos = p + UP, r = 7, time = 2.6 })
			local speed = me.speed
			me.speed = 0
			me.hover = hoverY - 1
			S.loop(function(dt, t)
				if not disc.Parent then
					return false
				end
				if t < 1.0 then
					ship = (p + UP * 40):Lerp(p + UP * hoverY, S.ease.out(t / 1.0))
				elseif t > 2.3 then
					ship = ship + UP * dt * 35 + side * dt * 10
				end
				local wob = math.sin(t * 5) * 0.08
				disc.CFrame = CFrame.new(ship) * CFrame.Angles(wob, 0, math.pi / 2)
				dome.CFrame = CFrame.new(ship + UP * 0.8)
				ring.CFrame = CFrame.new(ship - UP * 0.2) * CFrame.Angles(0, t * 4, math.pi / 2)
				ring.Color = (math.floor(t * 8) % 2 == 0) and GREEN or Color3.fromRGB(255, 255, 150)
				-- il raggio acceso mentre l'alieno scende
				if t >= 0.9 and t < 2.2 then
					beam.Transparency = 0.65 + 0.1 * math.sin(t * 20)
					beam.CFrame = CFrame.new(ship - UP * (hoverY / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				else
					beam.Transparency = 1
				end
				-- l'alieno cala nel raggio
				if me.alive then
					if t < 1.0 then
						me.hover = hoverY - 1
					elseif t < 2.0 then
						me.hover = (hoverY - 1) * (1 - S.ease.inOut(t - 1.0))
					end
				end
				if t > 3.1 then
					S.fade(disc, 0.3)
					S.fade(dome, 0.3)
					S.fade(ring, 0.3)
					S.remove(beam)
					return false
				end
				return true
			end, 4)
			S.cine(u, {
				title = "SONO ATTERRATI!",
				c = GREEN,
				shots = {
					{ from = p + toCam * 9 + UP * 1, at = p + UP * (hoverY + 2), t = 1.0, fov = 70 },
					{ from = p + toCam * (h * 2.2) + side * 2 + UP * (h * 0.7), at = p + UP * (h * 0.7), t = 1.0, fov = 50 },
				},
			})
			S.seq({
				{ 2.0, function()
					if me.alive and me.model then
						me.hover = 0
						me.speed = speed
						S.fx("spawn", { c = GREEN, pos = me.pos, r = 3 })
						S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-170), 0, math.rad(20)), 0.25)
						S.say(me.model, "BLIP BLOP! CIAO!", GREEN, 1.2)
					end
				end },
				{ 2.4, function()
					if me.alive and me.model then
						S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-170), 0, math.rad(-20)), 0.2)
					end
				end },
				{ 2.8, function()
					if me.alive and me.model then
						S.pose(me.model, "ArmR", CFrame.new(), 0.3)
					end
				end },
			})
			me.cool = G.now() + 2.2
			if me.special then
				me.special.next = G.now() + 2.4
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 3.5,
				range = 28,
				pause = 1.4,
				fn = function(me, t)
					-- prima i rimpiccioliti: uno alla volta nel barattolo
					local now = G.now()
					for o, untilT in pairs(rec.shrunk or {}) do
						if o.alive and untilT > now + 0.8 and (G.pos(o) - me.pos).Magnitude < 30 then
							return jar(me, o, rec)
						end
					end
					return ray(me, t, rec)
				end,
			}
		end,
	}
end
