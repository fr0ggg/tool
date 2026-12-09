-- ZANZARA TIGRE (stella R, summon): le tre zanzare a strisce pungono da lontano come sempre. Ogni tanto la
-- prima fa lo scherzo della NOTTE: accanto al nemico spunta un'abat-jour, "CLIC!", la luce si spegne e nel
-- buio parte il ronzio attorno alle sue orecchie, "ZZZ... BZZZ!" (i cerchi sono l'avviso). "CLIC!", luce
-- accesa: la zanzara resta ferma a mezz'aria con l'aria innocente, "...IO? NIENTE.". Poi scappa via
-- imbarazzata a tutta velocita' passandogli attraverso, "ZZZOOOM!", e da lontano: "SCUSA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(15, 15, 40)
	local LIGHT = Color3.fromRGB(255, 225, 120)
	local SHADE = Color3.fromRGB(240, 150, 170)
	local WOOD = Color3.fromRGB(150, 100, 60)

	local function night(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
		local c = G.fxColor(item.fx, cW)
		local L = 3.6
		S.hold(me, L)
		local h0 = me.hover or 8
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- l'abat-jour accanto al nemico e il buio attorno a lui
		local B = P + side * 4
		local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = WOOD, mat = "Wood", life = L, cf = CFrame.new(B + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		local pole = S.part({ size = Vector3.new(0.25, 3.4, 0.25), color = WOOD, mat = "Wood", life = L, cf = CFrame.new(B + UP * 1.9) })
		local shade = S.part({ shape = "Cylinder", size = Vector3.new(1.5, 2.4, 2.4), color = SHADE, mat = "Fabric", life = L, cf = CFrame.new(B + UP * 4) * CFrame.Angles(0, 0, math.pi / 2) })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = LIGHT, neon = true, life = L, cf = CFrame.new(B + UP * 3.3) })
		local dark = S.part({ shape = "Ball", size = Vector3.new(13, 13, 13), color = NIGHT, transp = 1, life = L, cf = CFrame.new(P + UP * 2) })
		local function lamp(on)
			bulb.Color = on and LIGHT or Color3.fromRGB(90, 90, 90)
			bulb.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
			dark.Transparency = on and 1 or 0.35
			S.show("label", B + UP * 5.5, { tx = "CLIC!", c = LIGHT, size = 0.7 })
		end
		-- orb = quanto gira attorno alla testa (0 = ferma)
		local st = { orb = 0, ang = 0, P = P }
		S.say(model, "ZZZ...", cW, 0.6)
		local from = me.pos
		S.anim(0.45, function(a)
			me.pos = S.ground(from:Lerp(P - d * 2.5, S.ease.out(a)))
			me.hover = h0 + (3.5 - h0) * a
		end)
		S.loop(function(dt)
			if not (me.alive and S.alive(rec) and dark.Parent) then
				return false
			end
			if t.alive then
				st.P = S.ground(G.pos(t))
			end
			if st.orb > 0 then
				st.ang = st.ang + dt * st.orb
				me.pos = st.P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 2.5
				me.hover = 3.5 + math.sin(st.ang * 3) * 0.6
			end
			return true
		end, 2.4)
		G.after(0.45, function()
			lamp(false)
			st.orb = 7
			S.warn(P, 3, 0.65, c)
		end, "zanzara buio")
		-- due ronzii nel buio
		local words = { "ZZZ...", "BZZZ!" }
		for i = 1, 2 do
			G.after(1.1 + (i - 1) * 0.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", st.P + UP * 4 + side * (i == 1 and -1.5 or 1.5), { tx = words[i], c = cW, size = 0.7 + i * 0.2 })
				S.show("ring", st.P + UP * 3, { c = cW, r = 2.5 })
				S.hit(me, st.P, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				if i == 1 then
					S.warn(st.P, 3, 0.55, c)
				else
					st.orb = 14
				end
			end, "zanzara ronzio")
		end
		-- luce accesa: ferma a mezz'aria
		local A, Q
		G.after(1.75, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			lamp(true)
			st.orb = 0
			A = me.pos
			Q = st.P
			S.show("spot", A, { c = LIGHT, r = 2 })
			S.say(model, "...IO? NIENTE.", cW, 0.7)
			S.warn(Q, 3.2, 0.7, c)
		end, "zanzara luce")
		-- scappa imbarazzata passandogli attraverso
		G.after(2.45, function()
			if not (me.alive and S.alive(rec) and A) then
				return
			end
			local dd = G.flatDir(A, Q)
			if dd.Magnitude < 0.1 then
				dd = d
			end
			local Z = Q + dd * 12
			local seen = {}
			local last = A + UP * 3.5
			S.show("label", Q + UP * 5, { tx = "ZZZOOOM!", c = cW, size = 1.2 })
			S.anim(0.3, function(a)
				me.pos = S.ground(A:Lerp(Z, a))
				me.hover = 3.5
				local now = me.pos + UP * 3.5
				S.sweep(me, last, now, 2.6, 7 * k, { knock = 25, up = 5, fx = item.fx, bag = rec }, seen)
				last = now
			end, function()
				S.say(model, "SCUSA!", cW, 0.6)
			end)
		end, "zanzara zoom")
		G.after(3, function()
			for _, p in ipairs({ foot, pole, shade, bulb, dark }) do
				S.fade(p, 0.4)
			end
		end, "zanzara via")
		return true
	end

	return {
		onUnit = function(u, rec)
			-- lo scherzo della notte lo fa solo la prima zanzara
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return night(me, t, rec)
				end,
			}
		end,
	}
end
