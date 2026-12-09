-- CARRELLO PORTABAGAGLI (stella R, mount): il carrello d'ottone che sfreccia nella hall resta. Ogni tanto
-- inchioda davanti al nemico e attorno a lui sale da terra la PORTA GIREVOLE dell'albergo, vetri e ottone
-- (il cerchio e' l'avviso): "PRIMA LEI!". Il carrello da' una spinta e la porta gira, gira, gira sempre piu'
-- veloce con lui dentro, "GIRA-GIRA!", finche' lo sputa fuori dall'altra parte: "ARRIVEDERCI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(215, 170, 60)
	local GLASS = Color3.fromRGB(190, 225, 245)
	local CARPET = Color3.fromRGB(140, 30, 50)
	local R = 4.5
	local H = 6.5

	local function door(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BRASS
		local cR = item.colors[2] or CARPET
		local c = G.fxColor(item.fx, cB)
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local L = 2.8
		local post = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.6, 0.6), color = cB, mat = "Metal", life = L })
		local roof = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 2 + 0.4, R * 2 + 0.4), color = cB, mat = "Metal", life = L })
		local mat = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2, R * 2), color = cR, mat = "Fabric", life = L })
		local wings = {}
		for i = 1, 4 do
			wings[i] = S.part({ size = Vector3.new(R - 0.3, H - 0.6, 0.2), color = GLASS, mat = "Glass", transp = 0.45, life = L })
		end
		local st = { y = -H - 1, ang = 0, spd = 0.4 }
		S.loop(function(dt)
			if not post.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local base = P + UP * st.y
			post.CFrame = CFrame.new(base + UP * (H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			roof.CFrame = CFrame.new(base + UP * H) * CFrame.Angles(0, 0, math.pi / 2)
			mat.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local cf = CFrame.new(base + UP * (H / 2)) * CFrame.Angles(0, st.ang + (i - 1) * math.pi / 2, 0)
				wings[i].CFrame = cf * CFrame.new((R - 0.3) / 2 + 0.3, 0, 0)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = (-H - 1) * (1 - S.ease.back(a))
		end)
		S.say(model, "PRIMA LEI!", cB, 0.8)
		S.warn(P, R + 0.5, 0.95, c)
		S.seq({
			{ 0.85, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.warn(P, R + 0.5, 0.9, c)
				S.show("label", P + UP * (H + 2), { tx = "SPINTA!", c = cB, size = 0.8 })
				S.anim(0.5, function(a)
					st.spd = 0.4 + 9 * a
				end)
			end },
			{ 1.0, function()
				if S.alive(rec) and me.alive then
					S.show("label", P + UP * (H + 3), { tx = "GIRA-GIRA!", c = c, size = 0.9 })
					S.hit(me, P, R, 4 * k, { knock = 6, fx = item.fx, bag = rec })
				end
			end },
			{ 1.4, function()
				if S.alive(rec) and me.alive then
					S.hit(me, P, R, 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
				end
			end },
			{ 1.85, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.spd = 14
				S.show("label", P + UP * (H + 4), { tx = "ARRIVEDERCI!", c = cB, size = 1.2 })
				S.show("ring", P + UP * 2, { c = GLASS, r = R + 3 })
				S.shake(P, 0.35)
				S.hit(me, P, R + 1, 10 * k, { knock = 46, up = 10, fx = item.fx, bag = rec })
			end },
			{ 2.2, function()
				S.anim(0.4, function(a)
					st.spd = 14 * (1 - a)
					st.y = -(H + 1) * S.ease.inOut(a)
				end)
			end },
			{ 2.55, function()
				S.fade(mat, 0.2)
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
				every = 7,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return door(me, t, rec)
				end,
			}
		end,
	}
end
