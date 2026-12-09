-- ZANZARA (stella D, creature): lo sciame ronza "ZZZZZ" attorno a un nemico e lo punge quattro volte:
-- a ogni puntura gli resta addosso un puntino rosso ("pic!"). Al quarto puntino scatta il PRURITO (scritta
-- e cerchio d'avviso): il nemico si molla tre schiaffi da solo cercando di prenderle ("SCIAF!"), e ogni
-- schiaffo passa un po' di vita a chi ha evocato lo sciame.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 50, 60)
	local BUZZ = Color3.fromRGB(190, 190, 200)

	local function itch(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		me.busy = true
		local u = S.owner(rec)
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, RED)
		S.say(model, "ZZZZZ", BUZZ, 1.2)
		S.show("glyphs", t, { tx = "Z", c = BUZZ, mode = "spin", dur = 2.2 })
		S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(40)), 0.1)
		S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-40)), 0.1)
		-- i puntini rossi restano attaccati al nemico
		local dots, offs = {}, {}
		S.loop(function(dt, tt)
			if tt > 3.6 or not t.alive then
				for i = 1, #dots do
					S.remove(dots[i])
				end
				return false
			end
			local p = G.pos(t)
			for i = 1, #dots do
				dots[i].CFrame = CFrame.new(p + offs[i])
			end
			return true
		end, 4)
		for i = 1, 4 do
			G.after((i - 1) * 0.45, function()
				if not (t.alive and me.alive) then
					return
				end
				local a = i * 1.7
				offs[i] = Vector3.new(math.cos(a) * 1.1, 0.4 + i * 0.35, math.sin(a) * 1.1)
				dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), cf = CFrame.new(G.pos(t) + offs[i]), color = c, neon = true, life = 4 })
				S.say(G.pos(t) + offs[i] + UP, "pic!", RED, 0.4)
			end)
		end
		S.seq({
			{ 1.5, function()
				if not (t.alive and me.alive) then
					return
				end
				S.show("label", t, { tx = "PRURITO!", c = RED })
				S.warn(S.ground(G.pos(t)), 3, 0.7, c)
			end },
		})
		for i = 1, 3 do
			G.after(2.2 + (i - 1) * 0.4, function()
				if i == 3 then
					me.busy = nil
				end
				if not (t.alive and me.alive and S.alive(rec)) or (G.pos(t) - me.pos).Magnitude > 24 then
					return
				end
				S.hitOne(me, t, 3 * k, { knock = 4, stun = 0.3, fx = rec.item.fx, bag = rec })
				S.show("label", t, { tx = "SCIAF!", c = Color3.new(1, 1, 1) })
				S.fx("hit", { pos = G.pos(t) + UP, c = RED })
				if u and u.alive then
					G.heal(u, 2 * k, u)
				end
			end)
		end
		G.after(3.1, function()
			if model.Parent then
				S.pose(model, "WingL", CFrame.new(), 0.2)
				S.pose(model, "WingR", CFrame.new(), 0.2)
			end
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo la prima zanzara guida lo sciame
			rec.zzLeader = rec.zzLeader or u
			if rec.zzLeader ~= u then
				return
			end
			u.special = {
				every = 6,
				range = 20,
				pause = 0.5,
				next = G.now() + 0.8,
				fn = function(me, t)
					return itch(me, t, rec)
				end,
			}
		end,
	}
end
