-- ROBOT TOSTAPANE (stella N, summon): spara fette roventi come sempre. Ogni tanto pero' si mette a fare
-- COLAZIONE: la leva scende, le fessure diventano arancioni, "TIC TIC TIC"... e il pane non esce. "...SI E'
-- INCEPPATO?". Il robot si gira verso il nemico (la corsia accesa e' l'avviso) e "POP!!": la fetta parte
-- di lato come una cannonata, travolge chi c'e' sulla corsia e il contraccolpo lo fa rinculare. La seconda
-- fetta invece schizza in alto e gli ricade in testa: "TUNK! ...AHIA, CROSTA.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(255, 120, 30)
	local BREAD = Color3.fromRGB(200, 140, 70)

	local function breakfast(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or Color3.fromRGB(200, 205, 215)
		local c = G.fxColor(item.fx, HOT)
		S.hold(me, 3.4)
		local h = S.height(model)
		local rad = math.clamp(me.radius or 1.5, 1, 3)
		local L = 3.4
		local lever = S.part({ size = Vector3.new(0.3, 0.3, 0.7), color = Color3.fromRGB(30, 30, 30), life = L })
		local glow, toast = {}, {}
		for i = 1, 2 do
			glow[i] = S.part({ size = Vector3.new(rad * 1.2, 0.1, 0.35), color = Color3.fromRGB(60, 60, 60), neon = true, life = L })
			toast[i] = S.part({ size = Vector3.new(rad * 1.1, rad * 1.1, 0.3), color = BREAD, life = L })
		end
		local st = { lev = 0, heat = 0, out = { 0, 0 }, free = { false, false } }
		S.loop(function(dt, tt)
			if not (lever.Parent and me.alive and model.Parent) then
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local base = S.face(me.pos, f)
			lever.CFrame = base * CFrame.new(rad + 0.2, h * (0.8 - st.lev * 0.45), 0)
			local col = Color3.fromRGB(60, 60, 60):Lerp(c, st.heat)
			for i = 1, 2 do
				local z = (i == 1) and -0.35 or 0.35
				glow[i].Color = col
				glow[i].CFrame = base * CFrame.new(0, h + 0.05, z)
				if not st.free[i] then
					toast[i].CFrame = base * CFrame.new(math.sin(tt * 40) * 0.05 * st.heat, h - rad * 0.55 + st.out[i], z)
				end
			end
			return true
		end, L)
		S.say(model, "COLAZIONE IN ARRIVO!", cS, 0.6)
		S.anim(0.25, function(a)
			st.lev = a
			st.out = { (1 - a) * rad * 0.5, (1 - a) * rad * 0.5 }
		end)
		S.anim(1.2, function(a)
			st.heat = a
		end)
		S.show("label", me.pos + UP * (h + 2), { tx = "TIC TIC TIC", c = c, size = 0.7 })
		local A, E, d
		G.after(0.4, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			local P = S.ground(G.pos(t))
			d = G.flatDir(me.pos, P)
			if d.Magnitude < 0.01 then
				d = me.facing or Vector3.new(0, 0, -1)
			end
			-- la fetta esce di lato: il tostapane si mette di traverso
			me.facing = Vector3.new(d.Z, 0, -d.X)
			A = me.pos + d * (rad + 0.5)
			E = P + d * 6
			local len = (E - A).Magnitude
			S.part({ size = Vector3.new(3.4, 0.1, len), color = c, neon = true, transp = 0.6, life = 1.3, cf = CFrame.lookAt((A + E) / 2 + UP * 0.06, E + UP * 0.06) })
			S.warn(P, 3, 0.9, c)
		end, "tostapane mira")
		G.after(1.0, function()
			if model.Parent then
				S.say(model, "...SI E' INCEPPATO?", cS, 0.5)
			end
		end, "tostapane dubbio")
		G.after(1.45, function()
			if not (A and me.alive and S.alive(rec) and toast[1].Parent) then
				return
			end
			st.free[1] = true
			st.lev = 0
			S.show("label", me.pos + UP * (h + 2.5), { tx = "POP!!", c = c, size = 1.3 })
			S.show("smoke", me.pos + UP * h, { c = Color3.fromRGB(90, 80, 70), n = 4, r = 1.2 })
			local seen, last = {}, A
			local Y = UP * (h * 0.6)
			S.anim(0.3, function(a)
				local p = A:Lerp(E, a)
				if toast[1].Parent then
					toast[1].CFrame = CFrame.lookAt(p + Y, p + Y + d) * CFrame.Angles(0, 0, a * 12)
				end
				local hits = S.sweep(me, last + Y, p + Y, 2.6, 11 * k, { knock = 18, up = 8, fx = item.fx, bag = rec }, seen)
				for i = 1, #hits do
					S.show("label", G.pos(hits[i]) + UP * 4, { tx = "TOAST!", c = BREAD, size = 1.1 })
					S.show("props", G.pos(hits[i]), { mode = "cube", c = BREAD, c2 = c, n = 8, size = 0.3 })
				end
				last = p
			end, function()
				S.fade(toast[1], 0.3)
			end)
			local back, from = -d * 2.5, me.pos
			S.anim(0.2, function(a)
				if me.alive then
					me.pos = from + back * S.ease.out(a)
				end
			end)
		end, "tostapane pop")
		G.after(2.0, function()
			if not (me.alive and toast[2].Parent) then
				return
			end
			st.free[2] = true
			S.anim(0.7, function(a)
				if toast[2].Parent and me.alive then
					local y = math.sin(a * math.pi) * 6
					toast[2].CFrame = CFrame.new(me.pos + UP * (h + 0.4 + y)) * CFrame.Angles(a * 9, 0, 0)
				end
			end, function()
				S.show("label", me.pos + UP * (h + 2), { tx = "TUNK!", c = BREAD, size = 1 })
				S.say(model, "AHIA... CROSTA.", cS, 0.6)
				S.fade(toast[2], 0.4)
			end)
		end, "tostapane testa")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 3.4,
				fn = function(me, t)
					return breakfast(me, t, rec)
				end,
			}
		end,
	}
end
