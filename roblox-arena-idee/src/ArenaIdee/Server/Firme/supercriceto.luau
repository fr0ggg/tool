-- SUPERCRICETO (stella K, summon): i tre criceti col mantello pizzicano come sempre. Ogni tanto uno grida
-- "FORZA DA EROE!": da terra spunta un SEME DI GIRASOLE dieci volte piu' grande di lui e il criceto lo
-- solleva sopra la testa, le zampette che tremano ("UFF... UFF..."), il mantellino che sventola. Poi lo
-- lancia sul nemico (il cerchio avvisa): "CRAC!", il seme si spacca in due gusci che schizzano ai lati,
-- e il criceto corre a mangiarsi il chicco che salta fuori: "GNAM!", e si sente subito meglio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(45, 42, 48)
	local STRIPE = Color3.fromRGB(235, 235, 225)
	local KERNEL = Color3.fromRGB(250, 235, 190)

	local function seed(me, t, rec)
		if me.cBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cape = item.colors[2] or Color3.fromRGB(220, 40, 40)
		local c = G.fxColor(item.fx, cape)
		me.cBusy = true
		S.hold(me, 2.9)
		local st = { h = 0, wob = 0, flying = false, pos = nil }
		-- il seme: due cunei schiena contro schiena con la riga bianca, e il mantellino
		local a1 = S.part({ shape = "Wedge", size = Vector3.new(1.6, 1.4, 2.4), color = SHELL, life = 3.2 })
		local a2 = S.part({ shape = "Wedge", size = Vector3.new(1.6, 1.4, 2.4), color = SHELL, life = 3.2 })
		local rib = S.part({ size = Vector3.new(0.2, 1.3, 4.6), color = STRIPE, life = 3.2 })
		local cl = S.part({ size = Vector3.new(1.4, 0.12, 1.6), color = cape, life = 2.6 })
		S.loop(function(dt, tt)
			if not (a1.Parent and me.model and me.model.Parent) then
				return false
			end
			local mc = S.cf(me.model)
			local base
			if st.pos then
				base = CFrame.new(st.pos) * CFrame.Angles(0, tt * 3, tt * 5)
			else
				base = mc * CFrame.new(math.sin(tt * 18) * st.wob, 1.2 + st.h, 0) * CFrame.Angles(0, math.pi / 2, math.sin(tt * 9) * st.wob * 0.3)
			end
			a1.CFrame = base * CFrame.new(0, 0, -1.2)
			a2.CFrame = base * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, math.pi, 0)
			rib.CFrame = base * CFrame.new(0.82, 0, 0)
			if cl.Parent then
				cl.CFrame = mc * CFrame.new(0, 0.9, 1.2) * CFrame.Angles(0.4 + math.sin(tt * 14) * 0.35, 0, 0)
			end
			return true
		end, 3.2)
		S.say(me.model, "FORZA DA EROE!", c, 0.8)
		S.show("smoke", G.pos(me), { c = Color3.fromRGB(150, 120, 80), n = 4 })
		S.anim(0.5, function(a)
			st.h = 2.2 * S.ease.back(a)
		end)
		local P
		S.seq({
			{ 0.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.wob = 0.35
				S.say(me.model, "UFF... UFF...", STRIPE, 0.8)
				S.pose(me.model, "LegFL", CFrame.Angles(0.4, 0, 0), 0.2)
				S.pose(me.model, "LegFR", CFrame.Angles(-0.4, 0, 0), 0.2)
				P = S.ground(t.alive and G.pos(t) or (me.pos + me.facing * 10))
				me.facing = G.flatDir(me.pos, P)
				S.warn(P, 4, 0.95, c)
			end },
			{ 1.05, function()
				if not (me.alive and S.alive(rec) and P and a1.Parent) then
					return
				end
				local from = S.cf(me.model).Position + UP * 3.4
				st.pos = from
				S.anim(0.45, function(a)
					st.pos = from:Lerp(P + UP * 1.2, a) + UP * (8 * 4 * a * (1 - a))
				end)
				S.pose(me.model, "LegFL", CFrame.new(), 0.2)
				S.pose(me.model, "LegFR", CFrame.new(), 0.2)
			end },
			{ 1.5, function()
				if not (S.alive(rec) and P and a1.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRAC!", c = STRIPE, size = 1.2 })
				S.shake(P, 0.6)
				S.hit(me, P, 4, 8 * k, { knock = 26, stun = 0.4, fx = item.fx, bag = rec })
				-- i due gusci schizzano ai lati, resta il chicco
				local side = Vector3.new(-(P.Z - me.pos.Z), 0, P.X - me.pos.X)
				side = side.Magnitude > 0.1 and side.Unit or Vector3.new(1, 0, 0)
				st.pos = nil
				S.remove(rib)
				S.fly(a1, a1.Position, P + side * 6 + UP * 0.7, 0.45, 3, function()
					S.fade(a1, 0.4)
				end, 2)
				S.fly(a2, a2.Position, P - side * 6 + UP * 0.7, 0.45, 3, function()
					S.fade(a2, 0.4)
				end, 2)
				local kern = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = KERNEL, life = 1.6, cf = CFrame.new(P + UP) })
				S.hit(me, P, 5.5, 3 * k, { knock = 14, fx = item.fx, bag = rec })
				G.after(0.5, function()
					if not (me.alive and kern.Parent) then
						return
					end
					S.fly(kern, kern.Position, G.pos(me) + UP, 0.4, 2, function()
						S.remove(kern)
						if me.alive and me.model then
							S.say(me.model, "GNAM!", KERNEL, 0.7)
							S.show("sparkle", G.pos(me), { c = KERNEL, n = 5 })
							G.heal(me, 8, me)
						end
					end)
				end, "supercriceto chicco")
			end },
			{ 2.9, function()
				me.cBusy = nil
				S.remove(cl)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.scN = (rec.scN or 0) + 1
			u.special = {
				every = 8,
				range = 30,
				pause = 2.9,
				next = G.now() + 0.4 + (rec.scN - 1) * 3,
				fn = function(me, t)
					return seed(me, t, rec)
				end,
			}
		end,
	}
end
