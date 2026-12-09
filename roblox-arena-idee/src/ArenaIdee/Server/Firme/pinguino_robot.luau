-- PINGUINO ROBOT (stella N, summon): i due pinguini d'acciaio sparano cubetti come sempre. Ogni tanto pero'
-- uno prova l'aggiornamento piu' atteso: "MODALITA' VOLO!". Dalla testa spunta un'elica, lui si alza
-- traballando e vola sopra il nemico tutto fiero, "VOLO! VOLO DAVVERO!" (sotto si accende il cerchio).
-- Poi l'elica tossisce, "PUT... PUT...", "...BATTERIA SCARICA." e lui piomba giu' di pancia come un
-- blocco di ghiaccio: "SPLAT!", cubetti dappertutto. L'elica rotola via: "I PINGUINI NON VOLANO.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(150, 230, 255)
	local STEEL = Color3.fromRGB(170, 175, 185)

	local function fly(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cI = item.colors[3] or ICE
		local c = G.fxColor(item.fx, cI)
		S.hold(me, 3.3)
		local h0 = me.hover or 0
		local h = S.height(model)
		local L = 3.2
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.2, 0.2), color = STEEL, mat = "Metal", life = L })
		local blades = {}
		for i = 1, 2 do
			blades[i] = S.part({ size = Vector3.new(3, 0.08, 0.45), color = cI, life = L })
		end
		local st = { spin = 0, rate = 0, lift = 0, attached = true }
		S.loop(function(dt, tt)
			if not (pole.Parent and me.alive and model.Parent) then
				return false
			end
			st.spin = st.spin + dt * st.rate
			me.hover = h0 + st.lift
			if st.attached then
				local top = me.pos + UP * (me.hover + h + 0.45)
				pole.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 2 do
					blades[i].CFrame = CFrame.new(top + UP * 0.45) * CFrame.Angles(0, st.spin + i * math.pi / 2, 0)
				end
			end
			return true
		end, L)
		S.say(model, "MODALITA' VOLO!", cI, 0.6)
		S.anim(0.5, function(a)
			st.rate = 30 * a
			st.lift = 6 * S.ease.out(a)
		end)
		local P
		G.after(0.45, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			local A = me.pos
			local d = G.flatDir(A, P)
			if d.Magnitude > 0.01 then
				me.facing = d
			end
			S.warn(P, 4, 1.3, c)
			S.say(model, "VOLO! VOLO DAVVERO!", cI, 0.7)
			S.anim(0.6, function(a)
				if me.alive then
					local side = Vector3.new(-d.Z, 0, d.X)
					me.pos = A:Lerp(P, S.ease.inOut(a)) + side * math.sin(a * 12) * 0.6
					st.lift = 6 + math.sin(a * 9) * 0.8
				end
			end)
		end, "pinguino vola")
		G.after(1.2, function()
			if not me.alive then
				return
			end
			S.show("label", me.pos + UP * (st.lift + h + 3), { tx = "PUT... PUT...", c = STEEL, size = 0.7 })
			S.show("smoke", me.pos + UP * (st.lift + h), { c = Color3.fromRGB(80, 80, 90), n = 3, r = 1 })
			S.anim(0.4, function(a)
				st.rate = 30 * (1 - a) + math.sin(a * 30) * 6
			end)
			S.say(model, "...BATTERIA SCARICA.", cI, 0.5)
		end, "pinguino tossisce")
		G.after(1.6, function()
			if not (P and me.alive and S.alive(rec)) then
				return
			end
			local y0 = st.lift
			local from = me.pos
			S.anim(0.18, function(a)
				st.lift = y0 * (1 - a * a)
				if me.alive then
					me.pos = from:Lerp(P, a)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.lift = 0
				S.show("label", P + UP * 5, { tx = "SPLAT!", c = cI, size = 1.3 })
				S.show("props", P + UP, { mode = "cube", c = cI, c2 = Color3.new(1, 1, 1), n = 12, size = 0.5 })
				S.fx("quake", { pos = P, r = 4 })
				S.shake(P, 0.5)
				S.hit(me, P, 4, 10 * k, { knock = 12, up = 6, fx = item.fx, bag = rec })
			end)
		end, "pinguino cade")
		G.after(2.2, function()
			if not (me.alive and pole.Parent) then
				return
			end
			st.attached = false
			local d = me.facing or Vector3.new(0, 0, -1)
			local land = S.ground(me.pos + Vector3.new(-d.Z, 0, d.X) * 4) + UP * 0.2
			for i = 1, 2 do
				S.fly(blades[i], blades[i].Position, land, 0.6, 3, nil, 2)
			end
			S.fly(pole, pole.Position, land, 0.6, 3)
			S.say(model, "I PINGUINI NON VOLANO.", cI, 0.7)
		end, "pinguino elica")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.3,
				fn = function(me, t)
					return fly(me, t, rec)
				end,
			}
		end,
	}
end
