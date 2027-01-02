-- SQUALO BALENA (stella D): il gigante gentile va a fare merenda. Davanti a lui si accende una corsia di
-- plancton luminoso che galleggia ("PLANCTON!"); poi nuota piano lungo la corsia a bocca spalancata (una
-- grande bocca scura si apre davanti al muso) e si mangia il plancton, inghiottendo chi ci sta sopra
-- ("GLOM!"). Si ferma, la bocca si chiude e si gonfia... e risputa tutto in un getto di bolle: "BURP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLANK = Color3.fromRGB(150, 255, 210)
	local BUBBLE = Color3.fromRGB(170, 220, 255)
	local MOUTH = Color3.fromRGB(25, 30, 45)

	local function snack(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PLANK)
		local h = math.clamp(me.height or 4, 3, 12)
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		local len = 22
		me.facing = dir
		S.hold(me, 3.6)
		S.say(model, "PLANCTON!", c, 0.9)
		-- la corsia di plancton (avviso: 0,9 s prima della nuotata)
		for i = 1, 3 do
			S.warn(S.ground(from + dir * (i * len / 3.5)), 4, 0.9, c)
		end
		local dots = {}
		for i = 1, 8 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, transp = 0.2, life = 2.2 })
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.anim(2, function(a)
			for i = 1, #dots do
				local d = dots[i]
				if d.Parent then
					local p = S.ground(from + dir * (2 + i * 2.4)) + side * math.sin(i * 2.1) * 2.2
					d.Position = p + UP * (1.5 + math.sin(a * 12 + i) * 0.6)
					-- lo squalo passa: il plancton sparisce nella bocca
					if (Vector3.new(me.pos.X - p.X, 0, me.pos.Z - p.Z)).Magnitude < 2.5 then
						S.remove(d)
					end
				end
			end
		end)
		-- la bocca: un ovale scuro davanti al muso che si spalanca
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = MOUTH, life = 3.4 })
		local open = 0
		S.loop(function()
			if not (mouth.Parent and me.alive) then
				S.remove(mouth)
				return false
			end
			local w = h * 0.55 * open + 0.2
			mouth.Size = Vector3.new(0.3, w, h * 0.7 * open + 0.2)
			mouth.CFrame = S.face(me.pos + UP * (h * 0.45) + me.facing * (h * 0.9), me.facing) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 3.4)
		S.anim(0.6, function(a)
			open = S.ease.back(a)
		end)
		local seen = {}
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local last = me.pos
				S.anim(1, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from + dir * (len * 0.75 * a))
					me.pos = p
					local got = S.sweep(me, last, p, 3.5, 6 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
					for i = 1, #got do
						S.status(got[i], "grab", 1.1, 1, me)
						S.show("label", G.pos(got[i]) + UP * 3, { tx = "GLOM!", c = BUBBLE })
					end
					last = p
				end)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- bocca chiusa, guance gonfie: avviso del getto
				S.anim(0.25, function(a)
					open = 1 - a
				end)
				S.say(model, "MMMPF...", BUBBLE, 0.7)
				for i = 1, 3 do
					S.warn(S.ground(me.pos + dir * (i * 5)), 3.5, 0.7, BUBBLE)
				end
			end },
			{ 2.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.15, function(a)
					open = a
				end)
				local m0 = me.pos + UP * (h * 0.45) + dir * (h * 0.6)
				S.show("label", m0 + UP * 3, { tx = "BURP!", c = BUBBLE })
				S.show("ring", m0, { c = BUBBLE, r = 6 })
				for i = 1, 8 do
					local b = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (0.6 + (i % 3) * 0.4), color = BUBBLE, transp = 0.45, mat = "Glass", life = 1 })
					S.fly(b, m0, m0 + dir * (10 + i * 1.3) + side * ((i % 4) - 1.5) * 1.6 + UP * (i % 3), 0.5 + i * 0.04, 1.5, function()
						S.remove(b)
					end)
				end
				S.line(me, me.pos, me.pos + dir * 18, 3, 8 * k, { knock = 60, up = 20, fx = item.fx, bag = rec })
			end },
			{ 3, function()
				open = 0
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3.6,
				next = G.now() + 1,
				fn = function(me, t)
					return snack(me, t, rec)
				end,
			}
		end,
	}
end
