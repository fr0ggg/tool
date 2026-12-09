-- REGGIA (stella J, evocazione): dietro di te sale il portone del palazzo reale, i due battenti dorati si
-- spalancano ("FATE LARGO!") e ne escono le guardie che caricano come sempre. Ogni tanto una guardia si
-- mette sull'attenti e allunga l'ALABARDA TELESCOPICA: "CLIC! CLIC! CLIC!", sempre piu' lunga verso il
-- cielo. Attorno a lei si accende un grande cerchio, l'alabarda si abbassa e la guardia fa una giravolta
-- completa: "SPAZZATA REALE!", e chi era nel cerchio vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local STONE = Color3.fromRGB(225, 215, 195)
	local WOOD = Color3.fromRGB(110, 70, 40)

	local function sweep(me, t, rec)
		local model = me.model
		if me.sweeping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.sweeping = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		S.hold(me, 2.3)
		local O = S.ground(G.pos(me))
		local d = G.flatDir(O, G.pos(t))
		me.facing = d
		local L = math.clamp((G.pos(t) - O).Magnitude + 3, 9, 20)
		local yaw0 = math.atan2(-d.X, -d.Z)
		local st = { len = 2, pitch = 0, yaw = yaw0 }
		local secs = {}
		for i = 1, 3 do
			secs[i] = S.part({ size = Vector3.new(0.5 - i * 0.08, 1, 0.5 - i * 0.08), color = item.colors[1] or WOOD, mat = "Metal", life = 2.4 })
		end
		local blade = S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.8, 1.4), color = c, mat = "Metal", life = 2.4 })
		local side = Vector3.new(-d.Z, 0, d.X)
		S.loop(function(dt, tt)
			if not (blade.Parent and me.alive) then
				return false
			end
			local H = G.pos(me) + side * 1.3
			local cf = CFrame.new(H) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(-st.pitch, 0, 0)
			local s = st.len / 3
			for i = 1, 3 do
				secs[i].Size = Vector3.new(secs[i].Size.X, s + 0.2, secs[i].Size.Z)
				secs[i].CFrame = cf * CFrame.new(0, (i - 0.5) * s, 0)
			end
			blade.CFrame = cf * CFrame.new(0, st.len + 0.6, 0)
			return tt < 2.3
		end, 2.4)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.3)
		S.say(model, "ATTENTI!", c, 0.5)
		for i = 1, 3 do
			G.after(0.1 + i * 0.17, function()
				if blade.Parent then
					local from = st.len
					S.anim(0.12, function(a)
						st.len = from + (L / 3) * a
					end)
					S.show("label", blade.Position + UP, { tx = "CLIC!", c = c, size = 0.6 })
				end
			end, "reggia clic")
		end
		S.seq({
			{ 0.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.warn(O, L, 0.85, c)
				S.anim(0.5, function(a)
					st.pitch = math.rad(88) * S.ease.inOut(a)
				end)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "SPAZZATA REALE!", c, 0.8)
				S.anim(0.45, function(a)
					st.yaw = yaw0 + a * math.pi * 2
				end)
				S.show("ring", O + UP, { c = c, r = L, dur = 0.4 })
				S.hit(me, O, L, 9 * k, { knock = 28, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				for i = 1, 3 do
					S.fade(secs[i], 0.3)
				end
				S.fade(blade, 0.3)
				me.sweeping = false
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local d = S.dir(u)
			local C = S.ground(G.pos(u) - d * 4)
			local face = S.face(C, d)
			local gold = item.colors[2] or GOLD
			local parts = {
				{ S.part({ size = Vector3.new(1.4, 8, 1.4), color = STONE, mat = "Marble", life = 3.2 }), CFrame.new(-3.4, 4, 0) },
				{ S.part({ size = Vector3.new(1.4, 8, 1.4), color = STONE, mat = "Marble", life = 3.2 }), CFrame.new(3.4, 4, 0) },
				{ S.part({ size = Vector3.new(8.4, 1.4, 1.8), color = STONE, mat = "Marble", life = 3.2 }), CFrame.new(0, 8.6, 0) },
				{ S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = gold, mat = "Metal", life = 3.2 }), CFrame.new(0, 9.9, 0) },
			}
			local doors = {
				S.part({ size = Vector3.new(2.7, 7, 0.4), color = gold, mat = "Metal", life = 3.2 }),
				S.part({ size = Vector3.new(2.7, 7, 0.4), color = gold, mat = "Metal", life = 3.2 }),
			}
			local st = { y = -10, open = 0 }
			S.loop(function(dt, t)
				if not doors[1].Parent then
					return false
				end
				local B = face * CFrame.new(0, st.y, 0)
				for i = 1, #parts do
					parts[i][1].CFrame = B * parts[i][2]
				end
				local a = st.open * 1.9
				doors[1].CFrame = B * CFrame.new(-2.7, 3.5, 0) * CFrame.Angles(0, a, 0) * CFrame.new(1.35, 0, 0)
				doors[2].CFrame = B * CFrame.new(2.7, 3.5, 0) * CFrame.Angles(0, -a, 0) * CFrame.new(-1.35, 0, 0)
				return t < 3
			end, 3.1)
			S.fx("uproot", { pos = C, r = 4 })
			S.anim(0.5, function(a)
				st.y = -10 * (1 - S.ease.out(a))
			end, function()
				S.anim(0.4, function(a)
					st.open = S.ease.back(a)
				end)
				S.say(C + UP * 11, "FATE LARGO!", gold, 0.9)
				S.show("confetti", C + UP * 8, { c = gold, c2 = item.colors[3] or Color3.fromRGB(200, 40, 40), n = 14 })
			end)
			G.after(2.3, function()
				S.anim(0.6, function(a)
					st.open = 1 - a
					st.y = -10 * a * a
				end)
			end, "reggia")
		end,
		onUnit = function(u, rec)
			rec.regN = (rec.regN or 0) + 1
			u.special = {
				every = 6,
				range = 20,
				pause = 2.3,
				next = G.now() + 0.6 + (rec.regN - 1) * 3,
				fn = function(me, t)
					return sweep(me, t, rec)
				end,
			}
		end,
	}
end
