-- ORNITOTTERO (stella L, cavalcatura): la macchina volante di legno carica come sempre. Ogni tanto pero'
-- punta un nemico e gli spuntano due grandi ALI di legno e tela: "PEDALA! PEDALA!", sbattono come matte e
-- lo portano su, proprio sopra di lui (sotto, il cerchio dell'ombra avvisa). In cima le ali si bloccano:
-- "UH OH...". Il motore a pedali si inceppa e l'ornitottero precipita di pancia sul nemico, "CRAC!",
-- tra assi e piume che volano. Poi si scrolla, "RIPARATO!", e riparte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 120, 70)
	local CLOTH = Color3.fromRGB(240, 225, 190)
	local RED = Color3.fromRGB(230, 70, 50)

	local function crash(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cC = item.colors[2] or CLOTH
		local c = G.fxColor(item.fx, RED)
		local H = S.height(model)
		local P = S.ground(G.pos(t))
		local start = me.pos
		local d = G.flatDir(start, P)
		local hover0 = me.hover or 0
		S.hold(me, 2.4)
		S.warn(P, 4.5, 1.45, c)
		S.say(model, "PEDALA! PEDALA!", cW, 0.9)
		-- le ali: un'asta di legno e una vela di tela per lato, attaccate al modello
		local wings = {}
		for s = -1, 1, 2 do
			wings[#wings + 1] = {
				s = s,
				spar = S.part({ size = Vector3.new(6, 0.3, 0.3), color = cW, mat = "Wood", life = 2.4 }),
				sail = S.part({ size = Vector3.new(5.6, 0.1, 2.4), color = cC, mat = "Fabric", life = 2.4 }),
			}
		end
		local st = { flap = 1, ang = 0 }
		S.loop(function(dt)
			if not (model.Parent and wings[1].spar.Parent) then
				return false
			end
			st.ang = st.ang + dt * 22 * st.flap
			local base = S.face(S.cf(model).Position + UP * (H * 0.25), d)
			for i = 1, #wings do
				local w = wings[i]
				local tilt = w.s * (math.sin(st.ang) * 0.7 * st.flap + (1 - st.flap) * 0.5)
				local cf = base * CFrame.new(w.s * 0.8, 0, 0) * CFrame.Angles(0, 0, tilt) * CFrame.new(w.s * 3, 0, 0)
				w.spar.CFrame = cf * CFrame.new(0, 0, -1.1)
				w.sail.CFrame = cf
			end
			return true
		end, 2.4)
		-- sale sopra il nemico
		S.anim(0.7, function(a)
			if me.alive then
				me.pos = S.ground(start:Lerp(P, S.ease.inOut(a)))
				me.facing = d
				me.hover = hover0 + 11 * S.ease.out(a)
			end
		end)
		S.show("glyphs", model, { tx = "~", c = cC, n = 6 })
		S.seq({
			{ 0.85, function()
				st.flap = 0
				if model.Parent then
					S.say(model, "UH OH...", c, 0.6)
				end
			end },
			{ 1.2, function()
				S.anim(0.25, function(a)
					if me.alive then
						me.hover = hover0 + 11 * (1 - a * a)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "CRAC!", c = cW, size = 1.4 })
					S.show("props", P, { c = cW, c2 = cC, n = 10, mode = "cube", size = 0.5 })
					S.fx("thud", { pos = P, r = 5 })
					S.shake(P, 0.6)
					S.hit(me, P, 4.5, 10 * k, { knock = 14, up = 16, stun = 0.7, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.9, function()
				for i = 1, #wings do
					S.fade(wings[i].spar, 0.4)
					S.fade(wings[i].sail, 0.4)
				end
				if model.Parent then
					S.say(model, "RIPARATO!", cW, 0.8)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.8,
				fn = function(me, t)
					return crash(me, t, rec)
				end,
			}
		end,
	}
end
