-- GOLEM DI SPAZZATURA (stella C): in battaglia fa la FRANA. Prima risucchia lattine e sacchetti da
-- terra ("SLURP!"), che gli volano addosso girando. Poi barcolla ("UH-OH...") mentre davanti a lui si
-- accende un grande cerchio, e crolla in avanti: una montagna di rifiuti si rovescia sul nemico e lo
-- seppellisce ("SEPOLTO!"), lento e puzzolente. Dopo un attimo i rifiuti tornano su di lui e si rialza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local JUNK = {
		Color3.fromRGB(130, 130, 135),
		Color3.fromRGB(60, 120, 60),
		Color3.fromRGB(120, 90, 60),
		Color3.fromRGB(200, 60, 50),
	}

	local function tilt(me, dur, deg)
		local model = me.model
		local h = math.clamp(me.height or 8, 3, 20)
		S.anim(dur, function(a)
			if me.alive and model.Parent then
				local look = me.facing or Vector3.new(0, 0, -1)
				local base = S.face(me.pos + UP * (me.hover or 0), look)
				S.place(model, base * CFrame.new(0, 0, -h * 0.3) * CFrame.Angles(math.rad(-deg) * math.sin(a * math.pi), 0, 0) * CFrame.new(0, 0, h * 0.3))
			end
		end)
	end

	local function landslide(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(140, 200, 60))
		S.hold(me, 3.6)
		local h = math.clamp(me.height or 8, 3, 20)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local spot = S.ground(G.pos(t))
		local r = 5.5 * math.max(1, math.sqrt(item.size or 1))
		-- 1) risucchio
		S.say(model, "SLURP!", c, 0.7)
		local junk = {}
		for i = 1, 7 do
			local ang = (i / 7) * math.pi * 2
			local from = S.ground(me.pos + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 9) + UP * 0.4
			local piece
			if i % 2 == 0 then
				piece = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.6, 0.6), color = JUNK[(i % 4) + 1], mat = "Metal", life = 4 })
			else
				piece = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.3), color = JUNK[(i % 4) + 1], mat = "Plastic", life = 4 })
			end
			junk[i] = piece
			S.fly(piece, from, me.pos + UP * h * 0.7, 0.6, 2, nil, 2)
		end
		-- 2) barcolla e crolla (cerchio d'avviso 0,9 s)
		S.seq({
			{ 0.6, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.say(model, "UH-OH...", Color3.new(1, 1, 1), 0.8)
				S.warn(spot, r, 0.9, c)
				tilt(me, 0.6, 12)
			end },
			{ 1.5, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				tilt(me, 1.2, 70)
				local top = me.pos + UP * h * 0.7
				for i = 1, #junk do
					local p = junk[i]
					local ang = (i / #junk) * math.pi * 2
					local land = S.ground(spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (r * 0.5)) + UP * (0.5 + (i % 3) * 0.6)
					if p.Parent then
						S.fly(p, top, land, 0.4, 3, nil, 1)
					end
				end
				S.seq({
					{ 0.4, function()
						if not S.alive(rec) then
							return
						end
						S.fx("thud", { pos = spot, r = r })
						S.show("props", spot + UP * 2, { mode = "cyl", c = JUNK[1], n = 10, size = 0.6 })
						local list = G.targets(me.team, spot + UP * 1.5, r)
						S.hit(me, spot + UP * 1.5, r, 11 * k, { knock = 15, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.4, 1, me)
							S.show("label", list[i].u, { tx = "SEPOLTO!", c = c })
						end
					end },
				})
			end },
			-- 3) i rifiuti tornano su di lui e si rialza
			{ 3.1, function()
				for i = 1, #junk do
					local p = junk[i]
					if p.Parent then
						if me.alive then
							S.fly(p, p.Position, me.pos + UP * h * 0.6, 0.4, 2, function()
								S.remove(p)
							end)
						else
							S.fade(p, 0.3)
						end
					end
				end
				if me.alive and model.Parent then
					S.say(model, "TUTTO A POSTO.", Color3.new(1, 1, 1), 0.8)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 24,
				pause = 3.4,
				fn = function(me, t)
					return landslide(me, t, rec)
				end,
			}
		end,
	}
end
