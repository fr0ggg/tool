-- PATTINI DA GHIACCIO (stella L, mount): i pattini scivolano e lasciano la scia gelata come sempre. Ogni
-- tanto pero' "IN PISTA!": disegnano attorno al nemico un grande OTTO sul ghiaccio, con lui proprio
-- nell'incrocio (la scia azzurra e' l'avviso). Finito l'otto, la scia si alza di colpo in punte di
-- ghiaccio, "CRIIIC!"; poi i pattini spiccano un salto girando tre volte e atterrano sull'incrocio: "TRIPLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local N = 16

	local function eight(me, t, rec)
		local model = me.model
		if me.otto or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		me.otto = true
		S.hold(me, 2.9)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(S.ground(me.pos), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local r = 3.2
		local h0 = me.hover or 0
		-- l'otto: due giri che si toccano nel punto P
		local function at(a)
			local th = (a < 0.5) and a * 2 * 2 * math.pi or (a - 0.5) * 2 * 2 * math.pi
			local sg = (a < 0.5) and 1 or -1
			return P + side * sg * r * (1 - math.cos(th)) + d * r * math.sin(th)
		end
		local trail = {}
		local last = at(0)
		S.say(model, "IN PISTA!", c, 0.7)
		S.warn(P, 3, 1.4, c)
		S.anim(1, function(a)
			if not me.alive then
				return
			end
			local p = at(a)
			local mv = p - last
			if mv.Magnitude > 0.01 then
				me.facing = Vector3.new(mv.X, 0, mv.Z).Unit
			end
			me.pos = p
			local want = math.floor(a * N)
			while #trail < want do
				local i = #trail + 1
				local q1, q2 = at((i - 1) / N), at(i / N)
				trail[i] = S.part({ size = Vector3.new(0.5, 0.15, (q2 - q1).Magnitude + 0.3), cf = CFrame.lookAt((q1 + q2) / 2 + UP * 0.1, q2 + UP * 0.1), color = c, neon = true, life = 2.8 })
			end
			last = p
		end)
		S.seq({
			{ 1.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CRIIIC!", c = c, size = 1.1 })
				for i = 1, #trail do
					local p = trail[i]
					if p.Parent then
						local cf = p.CFrame
						S.anim(0.15, function(a)
							if p.Parent then
								p.Size = Vector3.new(0.5 + a * 0.4, 0.15 + a * 2.4, p.Size.Z)
								p.CFrame = cf + UP * a * 1.2
								p.Material = Enum.Material.Ice
							end
						end)
					end
				end
				S.hit(me, P, 3, 5 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec })
				S.warn(P, 3.5, 0.75, c)
			end },
			-- salto con tre giri
			{ 1.15, function()
				if not me.alive then
					return
				end
				local A = me.pos
				S.say(model, "SALTO!", c, 0.5)
				S.anim(0.6, function(a)
					if not me.alive then
						return
					end
					local ang = a * 3 * 2 * math.pi
					me.facing = Vector3.new(math.cos(ang), 0, math.sin(ang))
					me.pos = A:Lerp(P, a)
					me.hover = h0 + math.sin(a * math.pi) * 7
				end, function()
					me.hover = h0
				end)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TRIPLO!", c = c, size = 1.4 })
				S.fx("nova", { c = c, pos = P, r = 5 })
				S.shake(P, 0.7)
				local _, list = S.hit(me, P, 3.5, 9 * k, { knock = 18, up = 10, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "freeze", 0.8, 1, me)
				end
				for i = 1, #trail do
					local p = trail[i]
					if p.Parent then
						local out = p.Position + G.flatDir(P, p.Position) * 5 + UP * 2
						S.fly(p, p.Position, out, 0.4, 2, function()
							S.fade(p, 0.2)
						end, 1)
					end
				end
			end },
			{ 2.6, function()
				me.otto = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return eight(me, t, rec)
				end,
			}
		end,
	}
end
