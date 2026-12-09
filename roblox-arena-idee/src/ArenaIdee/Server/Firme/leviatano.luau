-- LEVIATANO (stella E, creatura): il serpente marino carica come sempre. Ogni tanto l'arena si increspa
-- come un lago: una corsia di onde turchesi segna una linea dritta che passa dal nemico. Il leviatano la
-- percorre a tutta velocita' con tre grandi pinne dorsali che fendono il terreno tra spruzzi d'acqua,
-- poi in fondo si inarca "GROOOOH!" (cerchio d'avviso) e si rituffa alzando un muro d'acqua che travolge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DEEP = Color3.fromRGB(20, 60, 120)
	local FOAM = Color3.fromRGB(120, 230, 230)

	local function crossing(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or FOAM)
		local h = S.height(model)
		S.hold(me, 3) print("LEVDBG special", G.now(), S.mul(item))
		local a = me.pos
		local dir = G.flatDir(a, G.pos(t))
		local b = S.ground(G.pos(t) + dir * 8)
		local len = (Vector3.new(b.X - a.X, 0, b.Z - a.Z)).Magnitude
		-- la corsia di onde (avviso)
		S.part({ size = Vector3.new(6, 0.1, len), cf = CFrame.lookAt(S.ground((a + b) / 2) + UP * 0.1, S.ground(b) + UP * 0.1), color = c, neon = true, transp = 0.55, life = 0.8 })
		for i = 1, 3 do
			S.show("ring", S.ground(a:Lerp(b, i / 4)), { c = c, r = 4, n = 2 })
		end
		S.say(model, "SPLASH...", c, 0.7)
		local fins = {}
		for i = 1, 3 do
			fins[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, h * (0.7 - i * 0.12), h * 0.6), color = item.colors[1] or DEEP, transp = 1, life = 2.2 })
		end
		local seen = {}
		S.seq({
			{ 0.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local prev = me.pos
				S.anim(0.8, function(x)
					if not me.alive then
						return
					end
					me.pos = a:Lerp(b, S.ease.inOut(x))
					me.facing = dir
					for i = 1, 3 do
						local f = fins[i]
						f.Transparency = 0
						f.CFrame = S.face(me.pos - dir * (i - 1) * h * 0.55 + UP * (h * 0.9), dir)
					end
					if math.random() < 0.3 then
						S.show("smoke", me.pos, { c = c, n = 3 })
					end
					S.sweep(me, prev, me.pos, 4, 7 * k, { knock = 50, up = 15, fx = item.fx, bag = rec }, seen)
					prev = me.pos
				end, function()
					for i = 1, 3 do
						S.fade(fins[i], 0.3)
					end
				end)
			end },
			-- in fondo: si inarca e si rituffa
			{ 1.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "GROOOOH!", c, 0.8)
				S.pose(model, "Head", CFrame.Angles(math.rad(-50), 0, 0), 0.3)
				S.warn(b + dir * 3, 8, 0.6, c)
			end },
			{ 2.15, function()
				S.pose(model, "Head", CFrame.new(), 0.3)
				if not (me.alive and S.alive(rec)) then
					return
				end
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local at = b + dir * 3
				for i = 1, 5 do
					local p = S.ground(at + side * (i - 3) * 2.6)
					local wall = S.part({ size = Vector3.new(2.6, 1, 1.4), cf = S.face(p, dir), color = c, transp = 0.4, life = 1.6 })
					S.anim(0.3, function(x)
						if wall.Parent then
							local hh = 1 + 10 * S.ease.back(x) * (1 - math.abs(i - 3) * 0.15)
							wall.Size = Vector3.new(2.6, hh, 1.4)
							wall.CFrame = S.face(p + UP * hh / 2, dir)
						end
					end)
					S.fade(wall, 1.5)
				end
				S.show("props", at + UP * 2, { c = c, n = 10, mode = "ball" })
				S.shake(at, 0.8)
				print("LEVDBG wall", rec.sceneDmg) S.hit(me, at, 8, 9 * k, { knock = 85, up = 30, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 40,
				pause = 3,
				next = G.now() + 0.3,
				fn = function(me, t)
					return crossing(me, t, rec)
				end,
			}
		end,
	}
end
