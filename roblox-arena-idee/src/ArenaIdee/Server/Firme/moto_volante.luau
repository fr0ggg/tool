-- MOTO VOLANTE (stella L, mount): la moto che fluttua carica e spara laser come sempre. Ogni tanto si
-- ferma a mezz'aria e accende il CAMPO ANTIGRAVITA': sotto il nemico si accende un disco azzurro e lui
-- comincia a galleggiare insieme ai sassolini ("UUUUMMM..."). Poi la spia lampeggia: "OPS... BATTERIA
-- SCARICA!", il campo si spegne di colpo e giu' tutto quanto: "TUMP!". La moto riparte: "RICARICATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 220, 255)
	local ROCK = Color3.fromRGB(120, 115, 110)
	local RED = Color3.fromRGB(255, 60, 50)

	local function antigrav(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, cN)
		S.hold(me, 2.8)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		S.say(model, "CAMPO ANTIGRAVITA'!", cN, 0.8)
		S.warn(T, 4.5, 0.7, c)
		local under = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = cN, neon = true, transp = 0.4, life = 2.6, shadow = false })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 9, 9), color = cN, neon = true, transp = 0.5, life = 2.6, shadow = false,
			cf = CFrame.new(T + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(10, 8, 8), color = cN, transp = 0.85, life = 2.6, shadow = false,
			cf = CFrame.new(T + UP * 5) * CFrame.Angles(0, 0, math.pi / 2) })
		col.Transparency = 1
		local rocks = {}
		for i = 1, 5 do
			local a = i * math.pi * 2 / 5
			rocks[i] = { S.part({ size = Vector3.new(0.8, 0.6, 0.7), color = ROCK, mat = "Slate", life = 2.6 }), T + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 }
		end
		local st = { lift = 0, on = true }
		S.loop(function(dt, tt)
			if not (under.Parent and me.alive) then
				return false
			end
			under.CFrame = CFrame.new(me.pos + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			local flick = st.on and 0.4 or 0.95
			if st.blink then
				flick = (math.floor(tt * 14) % 2 == 0) and 0.4 or 0.9
			end
			under.Transparency = flick
			if disc.Parent then
				disc.Transparency = flick
			end
			for i = 1, #rocks do
				local r = rocks[i]
				if r[1].Parent then
					r[1].CFrame = CFrame.new(r[2] + UP * (0.3 + st.lift * (4 + i * 0.7) + math.sin(tt * 3 + i) * 0.3 * st.lift)) * CFrame.Angles(tt * i, tt, 0)
				end
			end
			return true
		end, 2.6)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				col.Transparency = 0.85
				S.show("label", T + UP * 6, { tx = "UUUUMMM...", c = cN, size = 0.9 })
				S.hit(me, T, 4.5, 3 * k, { knock = 1, up = 34, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					st.lift = S.ease.out(a)
				end)
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.blink = true
				S.say(model, "OPS... BATTERIA SCARICA!", RED, 0.8)
				S.warn(T, 5, 0.6, RED)
			end },
			{ 1.8, function()
				st.blink = false
				st.on = false
				col.Transparency = 1
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.15, function(a)
					st.lift = 1 - a
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 6, { tx = "TUMP!", c = ROCK, size = 1.3 })
					S.fx("thud", { pos = T, r = 5 })
					S.shake(T, 0.6)
					S.show("props", T + UP, { mode = "cube", c = ROCK, n = 6, size = 0.5 })
					S.hit(me, T, 5, 9 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.4, function()
				if me.alive and model.Parent then
					S.say(model, "RICARICATA!", cN, 0.6)
					S.fx("dash", { c = cN, model = model })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 22, pause = 2.6, next = G.now() + 0.5, fn = function(me, t)
				return antigrav(me, t, rec)
			end }
		end,
	}
end
