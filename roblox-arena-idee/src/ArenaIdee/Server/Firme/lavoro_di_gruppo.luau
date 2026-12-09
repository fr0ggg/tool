-- LAVORO DI GRUPPO (stella P, summon): i tre compagni ti aiutano tirando cartoncini, come sempre. Ogni
-- tanto si mettono a fare il PLASTICO: accanto al nemico due compagni lanciano uno dopo l'altro quattro
-- cubi di cartone colorato che si impilano in una torre, mentre il terzo sonnecchia, "ZZZ...". All'ultimo
-- si sveglia, ci pianta sopra la bandierina, "FINITO! FATTO TUTTO IO!"... la torre traballa (il cerchio e'
-- l'avviso), "ATTENTI!", e crolla addosso al nemico: "PATATRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(230, 70, 60), Color3.fromRGB(80, 190, 90), Color3.fromRGB(70, 120, 230), Color3.fromRGB(250, 200, 60) }
	local BS = 1.6

	local function project(me, t, rec)
		if not (t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or COLS[1])
		local mates = {}
		for i = 1, 3 do
			local m = rec.units[i]
			mates[i] = (m and m.alive and m.model and m.model.Parent) and m or me
		end
		local P = S.ground(G.pos(t))
		local f = G.flatDir(me.pos, P)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-f.Z, 0, f.X)
		local Q = P + side * 4.5
		local v = G.flatDir(Q, P)
		local axis = UP:Cross(v)
		local L = 3.2
		local st = { tilt = 0, placed = {} }
		local blocks = {}
		for i = 1, 4 do
			blocks[i] = S.part({ size = Vector3.new(BS, BS, BS), color = item.colors[((i - 1) % 3) + 1] or COLS[i], life = L, pos = mates[(i % 2) + 1].pos + UP * 2 })
		end
		local pole = S.part({ size = Vector3.new(0.15, 2, 0.15), color = Color3.fromRGB(240, 240, 240), transp = 1, life = L })
		local flag = S.part({ size = Vector3.new(0.1, 0.8, 1.2), color = COLS[4], transp = 1, life = L })
		local function slot(y)
			return CFrame.new(Q) * CFrame.fromAxisAngle(axis, st.tilt) * CFrame.new(0, y, 0)
		end
		S.loop(function(dt, tt)
			if not blocks[1].Parent then
				return false
			end
			for i = 1, 4 do
				if st.placed[i] then
					blocks[i].CFrame = slot(BS * (i - 0.5))
				end
			end
			pole.CFrame = slot(BS * 4 + 1)
			flag.CFrame = slot(BS * 4 + 1.6) * CFrame.new(0, 0, 0.6)
			return true
		end, L)
		S.say(mates[1].model or me.model, "AL LAVORO!", COLS[2], 0.5)
		S.say(mates[3].model or me.model, "ZZZ...", COLS[3], 0.8)
		for i = 1, 4 do
			G.after(0.05 + (i - 1) * 0.22, function()
				local b = blocks[i]
				if not (b.Parent and S.alive(rec)) then
					return
				end
				S.fly(b, b.Position, slot(BS * (i - 0.5)).Position, 0.25, 3, function()
					st.placed[i] = true
				end)
			end, "gruppo cubo")
		end
		S.seq({
			{ 1.0, function()
				pole.Transparency = 0
				flag.Transparency = 0
				S.say(mates[3].model or me.model, "FINITO! FATTO TUTTO IO!", COLS[4], 0.7)
				S.say(mates[1].model or me.model, "EHI!", COLS[2], 0.5)
			end },
			{ 1.1, function()
				if not S.alive(rec) then
					return
				end
				S.warn(P, 3.6, 0.75, c)
				S.say(Q + UP * 8, "ATTENTI!", c, 0.5)
				S.anim(0.5, function(a)
					st.tilt = math.sin(a * math.pi * 4) * 0.12
				end)
			end },
			{ 1.65, function()
				S.anim(0.25, function(a)
					st.tilt = (math.pi / 2) * a * a
				end)
			end },
			{ 1.9, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PATATRAC!", c = c, size = 1.3 })
				S.shake(P, 0.4)
				S.hit(me, P, 3.6, 9 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
				for i = 1, 4 do
					st.placed[i] = false
					local b = blocks[i]
					if b.Parent then
						S.fly(b, b.Position, S.ground(P + v * (i * 0.8) + side * math.random(-3, 3)) + UP * 0.8, 0.4, 3, nil, 2)
					end
				end
			end },
			{ 2.7, function()
				for i = 1, 4 do
					S.fade(blocks[i], 0.4)
				end
				S.fade(pole, 0.4)
				S.fade(flag, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- il plastico lo organizza solo il primo compagno
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.2,
				fn = function(me, t)
					return project(me, t, rec)
				end,
			}
		end,
	}
end
