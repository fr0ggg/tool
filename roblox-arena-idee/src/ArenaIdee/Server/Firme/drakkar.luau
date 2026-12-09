-- DRAKKAR (stella H, cavalcatura): la nave lunga carica all'assalto come sempre. Ogni tanto si ferma e
-- l'equipaggio grida "ALZATE LA VELA!": sull'albero sale la grande vela a strisce, si gonfia e poi si
-- stacca e plana come un lenzuolo gigante sul nemico (cerchio rosso). Chi c'e' sotto finisce impacchettato
-- nella vela ("IMPACCHETTATO!"), resta fermo un attimo e poi la vela si srotola di scatto e lo scaraventa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local WHITE = Color3.fromRGB(240, 235, 220)
	local WOOD = Color3.fromRGB(120, 80, 45)

	local function sail(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local red = item.colors[2] or RED
		local white = item.colors[3] or WHITE
		local h = S.height(model)
		me.busy = true
		S.hold(me, 2.6)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.say(model, "ALZATE LA VELA!", red, 0.9)
		local base = S.cf(model)
		local mast = S.part({ size = Vector3.new(0.5, 7, 0.5), cf = base * CFrame.new(0, h + 2.5, 0), color = WOOD, mat = "Wood", life = 2.8 })
		local cloth = S.part({ size = Vector3.new(6, 0.2, 0.2), color = red, mat = "Fabric", life = 2.8 })
		local stripe = S.part({ size = Vector3.new(1.6, 0.2, 0.25), color = white, mat = "Fabric", life = 2.8 })
		local cf = base * CFrame.new(0, h + 3.5, -0.4)
		local function put(c, sx, sy)
			cf = c
			if cloth.Parent then
				cloth.Size = Vector3.new(sx, sy, 0.2)
				cloth.CFrame = c
				stripe.Size = Vector3.new(sx * 0.28, sy, 0.25)
				stripe.CFrame = c
			end
		end
		-- la vela sale sull'albero e si gonfia
		S.anim(0.45, function(a)
			put(base * CFrame.new(0, h + 1 + 2.5 * a, -0.4), 6, 0.2 + 4.8 * S.ease.out(a))
		end)
		G.after(0.5, function()
			S.show("glyphs", cloth, { tx = "~", c = white, n = 4 })
			S.anim(0.2, function(a)
				put(base * CFrame.new(0, h + 3.5, -0.4 - 0.6 * a), 6 + 0.6 * a, 5)
			end)
		end, "vela")
		-- si stacca e plana sul nemico
		G.after(0.75, function()
			if not (me.alive and t.alive and S.alive(rec) and cloth.Parent) then
				me.busy = nil
				return
			end
			local P = S.ground(G.pos(t))
			local d = G.flatDir(G.pos(me), P)
			S.warn(P, 4.5, 0.9, red)
			S.say(model, "ALL'ARREMBAGGIO!", white, 0.8)
			local from = cf.Position
			S.anim(0.85, function(a)
				local p = from:Lerp(P + UP * 2, a) + UP * (6 * 4 * a * (1 - a))
				put(S.face(p, d) * CFrame.Angles(-math.pi / 2 * a, 0, a * 0.6), 6, 5)
			end, function()
				if not S.alive(rec) then
					return
				end
				local _, list = S.hit(me, P, 4.5, 8 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				S.show("label", P + UP * 6, { tx = "IMPACCHETTATO!", c = red, size = 1 })
				local v = list and list[1] and list[1].u
				-- il pacco: la vela si stringe attorno al nemico
				S.anim(0.9, function(a)
					local c = v and v.alive and G.pos(v) or (P + UP * 2.5)
					local s = 6 - 2.8 * S.ease.out(math.min(1, a * 3))
					put(CFrame.new(c) * CFrame.Angles(0, a * 3, 0), s, s * 0.9)
				end, function()
					S.show("label", P + UP * 5, { tx = "SROTOLA!", c = white, size = 1 })
					S.fx("poof", { pos = P + UP * 2, r = 3, c = white })
					if v and v.alive and me.alive then
						S.hitOne(me, v, 5 * k, { knock = 55, up = 25, fx = item.fx, bag = rec })
					end
					S.fade(cloth, 0.4)
					S.fade(stripe, 0.4)
				end)
			end)
		end, "drakkar")
		G.after(2.4, function()
			if mast.Parent then
				S.fade(mast, 0.3)
			end
			if model.Parent then
				S.say(model, "HURRA!", red, 0.6)
			end
			me.busy = nil
		end, "drakkar")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return sail(me, t, rec)
				end,
			}
		end,
	}
end
