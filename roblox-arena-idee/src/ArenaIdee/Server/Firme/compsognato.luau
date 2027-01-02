-- COMPSOGNATO (stella I, summon): i sei dinosaurini mordicchiano le caviglie come sempre. Ogni tanto pero'
-- passa una LIBELLULA preistorica gigante e si ferma a mezz'aria proprio sopra il nemico: "BZZZ!". I
-- dinosaurini impazziscono, "CIP! CIP!", le saltellano sotto e provano ad acchiapparla (il cerchio e'
-- l'avviso)... poi si tuffano tutti insieme: "MUCCHIO!", e finiscono tutti addosso al nemico. La libellula,
-- intanto, se ne vola via tranquilla: "MANCATA!". Il mucchio scoppia e i dinosaurini rimbalzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(40, 150, 170)
	local WING = Color3.fromRGB(200, 240, 255)
	local EYE = Color3.fromRGB(60, 200, 90)

	local function chase(me, t, rec)
		local model = me.model
		if rec.libellula or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(240, 220, 60))
		local team = { me }
		for _, o in ipairs(rec.units) do
			if o ~= me and o.alive and o.model and o.model.Parent and #team < 4 then
				team[#team + 1] = o
			end
		end
		rec.libellula = true
		local n = #team
		local P = S.ground(G.pos(t))
		local L = 3.4
		-- la libellula: corpo lungo, testa con gli occhioni, quattro ali che vibrano
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 0.45, 0.45), color = BODY, neon = true, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 0.9), color = EYE, life = L })
		local wings = {}
		for i = 1, 4 do
			wings[i] = S.part({ size = Vector3.new(2.4, 0.06, 0.6), color = WING, transp = 0.45, life = L })
		end
		local st = { pos = G.pos(me) + UP * 6, face = Vector3.new(1, 0, 0) }
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local f = st.face
			local cf = CFrame.lookAt(st.pos, st.pos + f) * CFrame.new(0, math.sin(tt * 6) * 0.2, 0)
			body.CFrame = cf * CFrame.new(0, 0, 0.9) * CFrame.Angles(0, math.pi / 2, 0)
			head.CFrame = cf * CFrame.new(0, 0, -0.9)
			for i = 1, 4 do
				local s = (i % 2 == 0) and 1 or -1
				local zz = (i <= 2) and -0.4 or 0.2
				local fl = math.sin(tt * 60 + i) * 0.5
				wings[i].CFrame = cf * CFrame.new(s * 1.1, 0.25, zz) * CFrame.Angles(0, 0, s * fl)
			end
			return S.alive(rec)
		end, L)
		-- arriva a zig zag e si ferma sopra il nemico
		local from = st.pos
		local hover = P + UP * 5
		S.anim(0.6, function(a)
			local p = from:Lerp(hover, a) + Vector3.new(math.sin(a * 18) * 1.5 * (1 - a), 0, 0)
			local mv = G.flatDir(st.pos, p)
			if mv.Magnitude > 0.1 then
				st.face = mv
			end
			st.pos = p
		end)
		S.show("label", P + UP * 8, { tx = "BZZZ!", c = BODY, size = 0.9 })
		-- i dinosaurini corrono sotto e saltellano in cerchio
		local spots = {}
		for i = 1, n do
			local d = team[i]
			S.hold(d, L)
			local a = (i - 1) * math.pi * 2 / n
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5)
			local p0 = S.ground(G.pos(d))
			S.anim(0.45, function(x)
				if d.alive then
					d.pos = S.ground(p0:Lerp(spots[i], x))
					d.facing = G.flatDir(p0, P)
				end
			end)
		end
		S.say(model, "CIP! CIP!", c, 0.6)
		S.anim(1.0, function(x)
			for i = 1, n do
				local d = team[i]
				if d.alive then
					d.hover = math.abs(math.sin(x * math.pi * 3 + i)) * 2.2
					d.facing = G.flatDir(spots[i], P)
				end
			end
		end)
		G.after(1.0, function()
			if not S.alive(rec) then
				return
			end
			if t.alive then
				P = S.ground(G.pos(t))
			end
			S.say(P + UP * 7, "PRESA?", c, 0.6)
			S.warn(P, 3.4, 0.7, c)
		end, "compsognato mira")
		G.after(1.7, function()
			if not S.alive(rec) then
				return
			end
			-- tutti in tuffo sul nemico, la libellula schizza via
			for i = 1, n do
				local d = team[i]
				if d.alive then
					local p0 = S.ground(G.pos(d))
					local to = P + Vector3.new(math.cos(i * 2), 0, math.sin(i * 2)) * 0.8
					S.anim(0.25, function(x)
						if d.alive then
							d.pos = S.ground(p0:Lerp(to, x))
							d.hover = 3 * math.sin(x * math.pi) + x * (i - 1) * 0.6
						end
					end)
				end
			end
			local f0 = st.pos
			S.anim(0.8, function(x)
				st.pos = f0 + UP * (x * 10) + st.face * (x * 6)
			end)
			S.say(st.pos + UP, "MANCATA!", BODY, 0.6)
			G.after(0.25, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "MUCCHIO!", c = c, size = 1.3 })
				S.show("smoke", P, { c = Color3.fromRGB(200, 190, 150), n = 3 })
				S.hit(me.alive and me or team[n], P, 3.4, 6 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
				S.warn(P, 4, 0.55, c)
			end, "compsognato mucchio")
		end, "compsognato tuffo")
		G.after(2.5, function()
			if not S.alive(rec) then
				return
			end
			S.show("label", P + UP * 5, { tx = "BOING!", c = c, size = 1 })
			S.hit(me.alive and me or team[n], P, 4, 4 * k, { knock = 16, up = 8, fx = item.fx, bag = rec })
			for i = 1, n do
				local d = team[i]
				if d.alive then
					local p0 = S.ground(G.pos(d))
					local a = (i - 1) * math.pi * 2 / n
					local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6)
					S.anim(0.35, function(x)
						if d.alive then
							d.pos = S.ground(p0:Lerp(to, x))
							d.hover = 3 * math.sin(x * math.pi)
						end
					end, function()
						S.release(d)
						d.hover = 0
					end)
				end
			end
			S.fade(body, 0.4)
			S.fade(head, 0.4)
			for i = 1, 4 do
				S.fade(wings[i], 0.4)
			end
		end, "compsognato boing")
		G.after(3.6, function()
			rec.libellula = nil
			for i = 1, n do
				S.release(team[i])
				team[i].hover = 0
			end
		end, "compsognato fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.compyN = (rec.compyN or 0) + 1
			u.special = {
				every = 9,
				range = 24,
				pause = 3.6,
				next = G.now() + 0.3 + (rec.compyN - 1) * 0.1,
				fn = function(me, t)
					return chase(me, t, rec)
				end,
			}
		end,
	}
end
