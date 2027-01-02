-- CARRELLO DELLE PULIZIE (stella N, mount): il carrello corre e lascia il lago di sapone come sempre. Ogni
-- tanto inchioda e dal secchio salta fuori il MOCIO, che si mette in posa da atleta: "SALTO CON IL MOCIO!".
-- Prende la rincorsa, pianta il manico per terra e scavalca tutto con un gran volteggio, atterrando di
-- testa sul nemico: "SPLAT!" (il cerchio avvisa). Poi si strizza da solo, "STRIZZ!", e la pozza fa fare
-- a tutti uno scivolone. Il mocio torna di volo nel secchio: "CANESTRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STICK = Color3.fromRGB(70, 140, 230)
	local MOP = Color3.fromRGB(240, 240, 235)
	local WATER = Color3.fromRGB(120, 200, 255)
	local LEN = 6

	local function vault(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[2] or STICK
		local c = G.fxColor(item.fx, WATER)
		S.hold(me, 2.9)
		local start = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		-- punto dove pianta il manico: la testa ricade proprio sul nemico
		local plant = P - d * LEN * math.sin(math.rad(70))
		local L = 2.9
		local stick = S.part({ size = Vector3.new(0.35, LEN, 0.35), color = cS, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 2), color = MOP, mat = "Fabric", life = L })
		-- base = punto basso del manico; ang = inclinazione (0 = dritto, gradi verso il nemico)
		local st = { base = start + UP * 3, ang = 180, spin = 0, done = false }
		S.loop(function(dt, tt)
			if st.done or not stick.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.base, st.base + d) * CFrame.Angles(-math.rad(st.ang), st.spin, 0)
			stick.CFrame = cf * CFrame.new(0, LEN / 2, 0)
			head.CFrame = cf * CFrame.new(0, LEN, 0) * CFrame.Angles(0, st.spin * 3, 0)
			return true
		end, L)
		S.say(model, "SALTO CON IL MOCIO!", cS, 0.8)
		-- il mocio esce dal secchio a testa in giu' e si raddrizza
		local b0 = st.base
		S.anim(0.35, function(a)
			st.base = b0:Lerp(start + UP * 0.5 + d * 2, a) + UP * 3 * math.sin(a * math.pi)
			st.ang = 180 - 160 * a
		end)
		S.seq({
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.warn(P, 4.5, 1, c)
				S.show("label", start + UP * 6, { tx = "RINCORSA!", c = cS, size = 0.7 })
				local r0 = st.base
				S.anim(0.35, function(a)
					st.base = r0:Lerp(plant, a) + UP * 0.6 * math.abs(math.sin(a * math.pi * 3))
					st.ang = 20 - 90 * a
				end)
			end },
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.base = plant
				S.show("label", plant + UP * 3, { tx = "HOP!", c = cS, size = 0.8 })
				S.anim(0.6, function(a)
					st.ang = -70 + 140 * a * a
				end)
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLAT!", c = MOP, size = 1.3 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.hit(me, P, 4.5, 8 * k, { knock = 12, up = 6, slow = 1.5, fx = item.fx, bag = rec })
				S.warn(P, 5.5, 0.6, c)
			end },
			{ 1.5, function()
				S.say(head, "STRIZZ!", WATER, 0.5)
				S.anim(0.45, function(a)
					st.spin = a * 10
				end)
				S.show("props", P + UP * 2, { c = c, n = 8, mode = "ball", size = 0.35 })
			end },
			{ 2.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SCIVOLONE!", c = c, size = 1.1 })
				S.hit(me, P, 5.5, 4 * k, { knock = 16, up = 10, stun = 0.4, fx = item.fx, bag = rec })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 9, 9), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, transp = 0.4, life = 1 })
				S.fade(puddle, 0.9)
				st.done = true
				local back = start + UP * 2 + side * 0.5
				S.fly(stick, stick.Position, back, 0.5, 6)
				S.fly(head, head.Position, back + UP, 0.5, 6, function()
					if model.Parent then
						S.say(model, "CANESTRO!", cS, 0.5)
					end
				end)
				S.fade(stick, 0.6)
				S.fade(head, 0.6)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 26,
				pause = 2.9,
				next = G.now() + 0.3,
				fn = function(me, t)
					return vault(me, t, rec)
				end,
			}
		end,
	}
end
