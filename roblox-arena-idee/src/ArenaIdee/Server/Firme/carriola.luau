-- CARRIOLA (stella H, cavalcatura): spinge e travolge come sempre. Ogni tanto inchioda e dalla vasca
-- spunta l'amico che ci viaggia dentro: "PRONTO?" "PRONTISSIMO!". Sotto il nemico si accende il cerchio,
-- le stanghe sbattono giu' come una catapulta e l'amico parte a volo d'angelo... e atterra di pancia sul
-- nemico: "SPANCIATA!". Poi si rialza, si spolvera e torna di corsa a saltare nella carriola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(120, 190, 255)

	local function launch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(80, 170, 60))
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		S.hold(me, 2.8)
		local friend = S.prop("biped", "builder", { item.colors[1] or c, item.colors[3] or Color3.fromRGB(180, 130, 80) }, 2.6 * sz)
		S.remove(friend, 3)
		local h = S.height(model)
		local inBasin = true
		local pop = 0
		S.loop(function()
			if not (inBasin and friend.Parent and model.Parent) then
				return false
			end
			S.place(friend, S.cf(model) * CFrame.new(0, h * 0.35 + pop * 1.2, 0))
			return true
		end, 1.2)
		S.anim(0.25, function(a)
			pop = S.ease.back(a)
		end)
		S.say(model, "PRONTO?", c, 0.6)
		local P = S.ground(G.pos(t))
		S.seq({
			{ 0.25, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 4 * sz, 1.25, c)
				S.show("spot", P, { c = c, r = 3, dur = 1.1 })
			end },
			{ 0.5, function()
				S.say(friend, "PRONTISSIMO!", c, 0.6)
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec) and friend.Parent) then
					return
				end
				inBasin = false
				S.fx("thud", { pos = S.ground(me.pos), r = 2 })
				S.show("label", G.pos(me) + UP * (h + 2), { tx = "HOPLA'!", c = c, size = 0.8 })
				S.fly(friend, S.cf(friend).Position, P + UP * 1.2, 0.5, 9, nil, 1)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				if friend.Parent then
					S.place(friend, S.face(P + UP * 0.8, G.flatDir(me.pos, P)) * CFrame.Angles(-math.pi / 2, 0, 0))
				end
				S.fx("thud", { pos = P, r = 4 * sz })
				S.show("ring", P + UP * 0.3, { c = WATER, r = 5 * sz, dur = 0.4 })
				S.show("label", P + UP * 5, { tx = "SPANCIATA!", c = c, size = 1.1 })
				local _, list = S.hit(me, P, 4 * sz, 10 * k, { knock = 16, up = 10, stun = 0.6, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.show("bubble", list[j].u, { tx = "MI HA PRESO DI PANCIA!", c = c })
				end
			end },
			{ 2.0, function()
				if not (friend.Parent and model.Parent) then
					return
				end
				S.say(friend, "TUTTO OK!", c, 0.5)
				S.fly(friend, P + UP * 1.2, G.pos(me) + UP * h * 0.4, 0.55, 4, function()
					S.fx("poof", { pos = G.pos(me) + UP * h * 0.5, r = 2, c = c })
					friend:Destroy()
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return launch(me, t, rec)
				end,
			}
		end,
	}
end
