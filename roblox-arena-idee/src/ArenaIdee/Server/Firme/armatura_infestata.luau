-- ARMATURA INFESTATA (stella L, summon): l'armatura vuota che para tutto e picchia forte resta. Ogni tanto
-- si batte i guanti di ferro sul petto vuoto come un tamburo, "DONG!" e "DOONG!", e il rimbombo arriva fino
-- al nemico (il cerchio a terra e' l'avviso). Poi il GUANTO destro si stacca da solo, "LA MANO! TORNA QUI!",
-- e corre per terra sulle sue cinque dita come un ragnetto di ferro. Arrivato ai piedi del nemico si alza,
-- prende la mira col dito... e gli tira una schicchera enorme: "TIC!", che lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(20, 20, 25)

	local function beat(me, t)
		if me.alive and me.model then
			S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-80), 0, math.rad(40)), t)
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-80), 0, math.rad(-40)), t)
			G.after(t + 0.05, function()
				if me.alive and me.model then
					S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-40), 0, math.rad(-10)), 0.12)
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-40), 0, math.rad(10)), 0.12)
				end
			end, "armatura pugno")
		end
	end

	local function play(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cI = item.colors[1] or Color3.fromRGB(160, 165, 175)
		local cN = item.colors[3] or Color3.fromRGB(90, 255, 120)
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(target))
		S.hold(me, 3.3)
		S.say(me.model, "QUI DENTRO NON C'E' NESSUNO!", cN, 0.9)
		local function dong(t0, word, dmg)
			G.after(t0 - 0.6, function()
				if S.alive(rec) then
					S.warn(P, 3.5, 0.6, c)
					beat(me, 0.45)
				end
			end, "armatura carica")
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", me.pos + UP * 5, { tx = word, c = cI, size = 1 })
				S.show("ring", P, { c = c, r = 4, n = 2 })
				S.hit(u, P, 3.5, dmg * k, { knock = 6, fx = item.fx, bag = rec })
			end, "armatura dong")
		end
		dong(0.7, "DONG!", 3)
		dong(1.3, "DOONG!", 3)
		-- il guanto: palmo + quattro dita + pollice
		local L = 3.4
		local palm = S.part({ size = Vector3.new(1.6, 0.6, 1.4), color = cI, mat = "Metal", life = L, transp = 1 })
		local fingers = {}
		for i = 1, 5 do
			fingers[i] = S.part({ size = Vector3.new(0.32, 0.32, 1.3), color = (i == 5) and DARK or cI, mat = "Metal", life = L, transp = 1 })
		end
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local st = { pos = me.pos + UP * 1, tilt = 0, flick = 0, walk = 0, on = false }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			if not st.on then
				return true
			end
			st.walk = st.walk + dt * 18
			local cf = S.face(st.pos, d) * CFrame.Angles(st.tilt, 0, 0)
			palm.CFrame = cf * CFrame.new(0, 0.9, 0)
			for i = 1, 4 do
				local x = (i - 2.5) * 0.4
				local lift = math.sin(st.walk + i * 1.6) * 0.5 * (1 - st.tilt)
				local bend = (i == 2) and -st.flick * 1.8 or 0
				fingers[i].CFrame = cf * CFrame.new(x, 0.6, -0.6) * CFrame.Angles(-0.9 + lift + bend, 0, 0) * CFrame.new(0, 0, -0.6)
			end
			fingers[5].CFrame = cf * CFrame.new(0.95, 0.7, 0) * CFrame.Angles(0, 0.9, 0) * CFrame.new(0, 0, -0.5)
			return S.alive(rec)
		end, L)
		G.after(1.45, function()
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			if target and target.alive then
				P = S.ground(G.pos(target))
				d = G.flatDir(me.pos, P)
				if d.Magnitude < 0.1 then
					d = me.facing or Vector3.new(0, 0, -1)
				end
			end
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-20), 0, math.rad(20)), 0.2)
			S.say(me.model, "LA MANO! TORNA QUI!", cN, 0.9)
			palm.Transparency = 0
			for i = 1, 5 do
				fingers[i].Transparency = 0
			end
			st.on = true
			local A = S.ground(me.pos + d * 1.5)
			local B = S.ground(P - d * 2.2)
			S.show("glyphs", A + UP * 2, { tx = "TIC TIC TIC", c = cI, n = 3, mode = "rise", dur = 0.6 })
			S.anim(0.75, function(a)
				st.pos = A:Lerp(B, a) + UP * math.abs(math.sin(a * 18)) * 0.2
			end, function()
				if not S.alive(rec) then
					return
				end
				S.warn(P, 3.2, 0.7, c)
				S.say(palm, "MIRA...", cN, 0.5)
				S.anim(0.3, function(a)
					st.tilt = 0.9 * S.ease.out(a)
					st.flick = a
				end)
			end)
		end, "armatura guanto")
		G.after(2.9, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.flick = -0.6
			S.show("label", P + UP * 6, { tx = "TIC!", c = cI, size = 1.4 })
			S.show("glyphs", P + UP * 4, { tx = "***", c = cN, n = 5, mode = "spin", dur = 0.9 })
			S.fx("pulse", { c = c, pos = P + UP, r = 3 })
			S.hit(u, P, 3.2, 9 * k, { knock = 40, up = 8, stun = 0.5, fx = item.fx, bag = rec })
			G.after(0.25, function()
				S.fade(palm, 0.3)
				for i = 1, 5 do
					S.fade(fingers[i], 0.3)
				end
			end, "armatura guanto via")
		end, "armatura schicchera")
		G.after(3.3, function()
			if me.alive and me.model then
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
			end
		end, "armatura riposo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3.3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
