-- DRAGO MECCANICO (stella G, summon): il drago di lamiera vola e sputa fiamme come sempre, ma ogni tanto
-- si ferma a mezz'aria e la grande CHIAVE A MOLLA sulla sua schiena gira da sola: "TIC! TAC! TIC!".
-- A ogni scatto a terra si accende una corsia che porta al nemico. Poi spalanca le fauci e sputa tre
-- ingranaggi roventi che rotolano lungo le corsie e si scontrano sopra di lui: "CLANG!" e scoppio di bulloni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(190, 130, 60)
	local HOT = Color3.fromRGB(255, 90, 40)

	local function windUp(me, t, rec)
		if me.winding or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or HOT)
		me.winding = true
		S.hold(me, 2.6)
		local model = me.model
		local h = S.height(model)
		local P = S.ground(G.pos(t))
		local O = S.ground(G.pos(me))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		me.facing = d
		-- la chiave a molla sulla schiena
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.5, 0.5), color = BRONZE, mat = "Metal", life = 2.6 })
		local bowA = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2, 2.2), color = BRONZE, mat = "Metal", life = 2.6 })
		local bowB = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2, 2.2), color = BRONZE, mat = "Metal", life = 2.6 })
		local st = { turn = 0 }
		S.loop(function()
			if not (shaft.Parent and model.Parent) then
				return false
			end
			local base = S.cf(model) * CFrame.new(0, h * 0.55, h * 0.2) * CFrame.Angles(0, 0, math.rad(90))
			shaft.CFrame = base * CFrame.Angles(st.turn, 0, 0)
			bowA.CFrame = base * CFrame.new(1.2, 0, 0) * CFrame.Angles(st.turn, 0, 0) * CFrame.new(0, 0, 0.9) * CFrame.Angles(0, math.rad(90), 0)
			bowB.CFrame = base * CFrame.new(1.2, 0, 0) * CFrame.Angles(st.turn, 0, 0) * CFrame.new(0, 0, -0.9) * CFrame.Angles(0, math.rad(90), 0)
			return true
		end, 2.6)
		-- tre corsie: centrale e due laterali che convergono sul nemico
		local starts = { O, O + side * 7, O - side * 7 }
		local words = { "TIC!", "TAC!", "TIC!" }
		for i = 1, 3 do
			G.after((i - 1) * 0.25, function()
				if not model.Parent then
					return
				end
				S.anim(0.2, function(a)
					st.turn = ((i - 1) + a) * math.pi / 2
				end)
				S.say(model, words[i], BRONZE, 0.3)
				local a0 = starts[i]
				local dd = G.flatDir(a0, P)
				local len = (Vector3.new(P.X - a0.X, 0, P.Z - a0.Z)).Magnitude
				S.part({ size = Vector3.new(1.6, 0.1, len), color = c, neon = true, transp = 0.45, life = 1.5 - (i - 1) * 0.25,
					cf = S.face(a0 + dd * (len / 2) + UP * (0.08 + i * 0.01), dd) })
			end, "drago_meccanico")
		end
		S.warn(P, 3.5, 1.1, c)
		-- le fauci si aprono e partono gli ingranaggi
		G.after(1, function()
			if not (S.alive(rec) and me.alive and model.Parent) then
				return
			end
			S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.15)
			S.say(model, "SCATTO!", c, 0.6)
			for i = 1, 3 do
				local gear = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = BRONZE, mat = "Metal", life = 1.5 })
				local glow = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = c, neon = true, transp = 0.4, life = 1.5 })
				local a0 = starts[i] + UP * 1.5
				local dd = G.flatDir(a0, P)
				local b = P + UP * 1.5
				local seen, last = {}, a0
				S.anim(0.5, function(a)
					local p = a0:Lerp(b, a)
					local cf = S.face(p, dd) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(-a * 20, 0, 0)
					if gear.Parent then
						gear.CFrame = cf
						glow.CFrame = cf
					end
					S.sweep(me, last, p, 1.8, 3 * k, { knock = 15, burn = 1, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.fade(gear, 0.3)
					S.fade(glow, 0.3)
				end)
			end
		end, "drago_meccanico")
		G.after(1.5, function()
			if model.Parent then
				S.pose(model, "Jaw", CFrame.new(), 0.2)
			end
			if not S.alive(rec) then
				return
			end
			S.show("label", P + UP * 6, { tx = "CLANG!", c = BRONZE, size = 1.3 })
			S.show("props", P + UP * 2, { mode = "cyl", c = BRONZE, n = 12, size = 0.5 })
			S.boom(me, P, 3.5, 6 * k, { knock = 40, up = 25, fx = item.fx, c = c, bag = rec })
		end, "drago_meccanico")
		G.after(2.4, function()
			me.winding = nil
		end, "drago_meccanico")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 1,
				next = G.now() + 0.6,
				fn = function(me, t)
					return windUp(me, t, rec)
				end,
			}
		end,
	}
end
