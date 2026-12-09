-- CARROZZA A VAPORE (stella S, mount): quattro posti, una ciminiera e nessun cavallo: travolge tutto, come
-- sempre. Ogni tanto pero' si ferma vicino al nemico, la portiera si spalanca e srotola il tappetino:
-- "PREGO, SALGA!" (il cerchio e' l'avviso). Lo risucchia accanto a se' con uno "SLURP!", poi sobbalza
-- tutta sulle molle, "DLONG! DLONG!", mentre la ciminiera sbuffa nuvolette, e alla fine lo rispedisce
-- fuori dalla portiera con il suo biglietto timbrato: "CAPOLINEA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(180, 120, 60)
	local CARPET = Color3.fromRGB(200, 40, 60)
	local PUFF = Color3.fromRGB(245, 245, 250)
	local TICKET = Color3.fromRGB(255, 240, 190)

	local function board(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BRONZE
		local c = G.fxColor(item.fx, CARPET)
		S.hold(me, 3.2)
		local h = S.height(model)
		local P = S.ground(G.pos(t))
		local right = S.cf(model).RightVector
		local sgn = ((P - me.pos):Dot(right) >= 0) and 1 or -1
		local hw = h * 0.5
		local door = S.lid(model, { size = Vector3.new(0.3, h * 0.5, h * 0.45), pos = Vector3.new(sgn * hw, h * 0.45, 0), color = cB, hinge = Vector3.new(0, 0, h * 0.225), axis = "y" })
		S.remove(door.part, 3.2)
		door:open(0.3, 100 * sgn)
		local D = S.ground(me.pos + right * sgn * (hw + 0.3))
		local dv = G.flatDir(D, P)
		if dv.Magnitude < 0.1 then
			dv = right * sgn
		end
		local len = math.max(2, (P - D).Magnitude)
		local carpet = S.part({ size = Vector3.new(2.2, 0.15, 0.1), color = CARPET, life = 3.2 })
		S.anim(0.4, function(a)
			if carpet.Parent then
				local l = 0.1 + len * S.ease.out(a)
				carpet.Size = Vector3.new(2.2, 0.15, l)
				carpet.CFrame = S.face(D + UP * 0.1 + dv * (l / 2), dv)
			end
		end)
		S.say(model, "PREGO, SALGA!", cB, 0.8)
		S.warn(P, 3.5, 0.85, c)
		S.seq({
			{ 0.85, function()
				if not (t.alive and me.alive) then
					return
				end
				local tp = G.pos(t)
				if Vector3.new(tp.X - P.X, 0, tp.Z - P.Z).Magnitude <= 4.5 then
					S.show("label", P + UP * 5, { tx = "SLURP!", c = c, size = 1.2 })
					S.hitOne(me, t, 4 * k, { knock = -32, stun = 1.5, fx = item.fx, bag = rec })
				end
				S.anim(0.25, function(a)
					if carpet.Parent then
						local l = 0.1 + len * (1 - a)
						carpet.Size = Vector3.new(2.2, 0.15, l)
						carpet.CFrame = S.face(D + UP * 0.1 + dv * (l / 2), dv)
					end
				end)
				door:close(0.2)
				S.warn(me.pos, hw + 3.5, 1.4, c)
			end },
		})
		for i = 1, 2 do
			G.after(1.4 + (i - 1) * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", me.pos + UP * (h + 2 + i), { tx = "DLONG!", c = cB, size = 1 + i * 0.15 })
				S.show("smoke", me.pos + UP * (h + 1), { c = PUFF, n = 3 })
				S.show("shake", me.pos, { r = 14, size = 0.4 })
				S.fx("thud", { pos = me.pos, r = hw + 2 })
				S.hit(me, me.pos, hw + 3.5, 2 * k, { knock = 0, up = 8, stun = 0.5, fx = item.fx, bag = rec })
			end, "carrozza_a_vapore dlong")
		end
		S.seq({
			{ 2.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				door:open(0.15, 110 * sgn)
				S.show("label", me.pos + UP * (h + 4), { tx = "CAPOLINEA!", c = cB, size = 1.3 })
				S.fx("blast", { c = PUFF, pos = D + UP * 2, r = 3 })
				S.hit(me, me.pos, hw + 3.5, 9 * k, { knock = 40, up = 12, fx = item.fx, bag = rec })
				local tk = S.part({ size = Vector3.new(1.4, 0.05, 0.8), color = TICKET, life = 1.6 })
				S.fly(tk, D + UP * 2, S.ground(D + dv * 9) + UP * 0.2, 0.7, 4, function()
					S.say(tk, "BIGLIETTO!", TICKET, 0.6)
				end, 2)
			end },
			{ 2.6, function()
				door:close(0.25)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 22, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return board(me, t, rec)
			end }
		end,
	}
end
