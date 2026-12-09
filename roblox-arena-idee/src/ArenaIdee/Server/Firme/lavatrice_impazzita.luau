-- LAVATRICE IMPAZZITA (stella N, summon): la lavatrice che salta per l'arena e travolge resta. Ma ogni
-- tanto si ferma, "SCELGO IL PROGRAMMA!", e sopra di lei spunta la sua MANOPOLA gigante che gira a scatti.
-- "CLIC! PRELAVAGGIO": spara una palla di schiuma sul nemico. "CLIC! RISCIACQUO": un getto d'acqua dritto
-- su di lui. "CLIC! ASCIUGATURA": una folata d'aria che lo solleva e lo fa girare frastornato. Ogni
-- programma ha il suo cerchio d'avviso. Alla fine, soddisfatta: "TUTTO PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(245, 250, 255)
	local WATER = Color3.fromRGB(90, 170, 255)
	local AIR = Color3.fromRGB(220, 240, 255)
	local KNOB = Color3.fromRGB(70, 75, 85)

	local function programs(me, t, rec)
		if rec.progBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.progBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(240, 240, 240)
		local c = G.fxColor(item.fx, WATER)
		local L = 3.6
		S.hold(me, 3.2)
		local h = S.height(me.model)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		-- la manopola gigante dei programmi, sopra la lavatrice
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = cW, life = L })
		local tick = S.part({ size = Vector3.new(0.3, 1.2, 0.25), color = KNOB, life = L })
		local st = { ang = 0 }
		S.loop(function()
			if not dial.Parent then
				return false
			end
			local cf = S.face(me.pos + UP * (h * 0.5 + 2.2), d) * CFrame.Angles(0, math.pi / 2, 0)
			dial.CFrame = cf
			tick.CFrame = cf * CFrame.Angles(st.ang, 0, 0) * CFrame.new(-0.35, 0.8, 0)
			return S.alive(rec)
		end, L)
		local function click(name, col)
			S.anim(0.15, function(a)
				st.ang = st.ang + 0.08
			end)
			S.show("label", me.pos + UP * (h * 0.5 + 4.5), { tx = "CLIC! " .. name, c = col, size = 0.9 })
			if t.alive then
				P = S.ground(G.pos(t))
			end
			S.warn(P, 3.6, 0.65, col)
		end
		S.say(me.model, "SCELGO IL PROGRAMMA!", cW, 0.7)
		S.seq({
			{ 0.25, function()
				click("PRELAVAGGIO", FOAM)
			end },
			{ 0.5, function()
				local glob = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = FOAM, life = 1 })
				S.fly(glob, me.pos + UP * h * 0.5, P + UP * 1, 0.4, 4, function()
					S.remove(glob)
				end)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SCIUFF!", c = FOAM, size = 1 })
				S.show("props", P + UP, { mode = "ball", c = FOAM, n = 8, size = 0.5 })
				S.hit(me, P, 3.6, 4 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.1, function()
				click("RISCIACQUO", WATER)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local from = me.pos + UP * (h * 0.4) + d * 1.5
				S.fx("line", { c = WATER, from = from, to = P + UP, w = 0.8 })
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = WATER, size = 1 })
				S.show("smoke", P, { c = WATER, n = 4 })
				S.hit(me, P, 3.6, 4 * k, { knock = 12, fx = item.fx, bag = rec })
			end },
			{ 1.95, function()
				click("ASCIUGATURA", AIR)
			end },
			{ 2.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.fx("cone", { c = AIR, dir = d, from = me.pos + UP, range = (P - me.pos).Magnitude + 3 })
				S.show("label", P + UP * 6, { tx = "FUUUSH!", c = AIR, size = 1.3 })
				S.show("glyphs", P + UP * 2, { tx = "~ ~ ~", c = AIR, n = 4, mode = "rise", dur = 0.7 })
				local _, got = S.hit(me, P, 3.6, 7 * k, { knock = 22, up = 16, fx = item.fx, bag = rec })
				for i = 1, #got do
					S.status(got[i].u, "confuse", 1.2, 1, me)
				end
			end },
			{ 3.0, function()
				S.fade(dial, 0.3)
				S.fade(tick, 0.3)
				if me.model and me.model.Parent then
					S.say(me.model, "TUTTO PULITO!", cW, 0.8)
				end
			end },
			{ 3.6, function()
				rec.progBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return programs(me, t, rec)
				end,
			}
		end,
	}
end
