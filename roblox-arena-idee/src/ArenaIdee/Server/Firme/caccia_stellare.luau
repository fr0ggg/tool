-- CACCIA STELLARE (stella L, mount): il caccia bianco e rosso vola e spara laser come sempre. Ogni tanto il
-- pilota fa il fenomeno: "VOLO ROVESCIATO!", si gira a pancia all'aria e passa basso sopra il nemico a testa
-- in giu'... ma ha dimenticato di chiudere la cabina! "OPS, LA MERENDA!": gli piovono addosso il thermos e
-- il panino (il cerchio e' l'avviso), e per ultimo il pesantissimo MANUALE DI VOLO: "TONF!". Poi il caccia
-- si raddrizza e torna al suo posto come se niente fosse.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 250)
	local RED = Color3.fromRGB(255, 50, 70)
	local BREAD = Color3.fromRGB(225, 180, 110)
	local BOOK = Color3.fromRGB(40, 70, 160)

	local function hide(model, on, saved)
		if on then
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					saved[#saved + 1] = { p, p.Transparency }
					p.Transparency = 1
				end
			end
		else
			for i = 1, #saved do
				local p = saved[i][1]
				if p.Parent then
					p.Transparency = saved[i][2]
				end
			end
		end
	end

	local function drop(me, rec, obj, from, to, t, label, r, dmg, opts)
		S.fly(obj, from, to, t, 0, function()
			S.remove(obj, 0.4)
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", to + UP * 4, { tx = label, c = obj.Color, size = (dmg > 5) and 1.4 or 0.8 })
			S.hit(me, to, r, dmg, opts)
		end, 1.5)
	end

	local function stunt(me, t, rec)
		local model = me.model
		if me.firma or not (me.alive and model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		me.firma = true
		me.dash = nil
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local home = S.cf(model)
		local d = G.flatDir(home.Position, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 7
		local A = P - d * 14 + UP * H
		local B = P + d * 14 + UP * H
		-- il vero caccia resta fermo e invisibile: vola una copia che si puo' girare
		local saved = {}
		local copy = S.model(item, { height = S.height(model) })
		hide(model, true, saved)
		S.remove(copy, 2.5)
		local st = { pos = home.Position, dir = d, roll = 0 }
		local function put()
			if copy.Parent then
				S.place(copy, CFrame.lookAt(st.pos, st.pos + st.dir) * CFrame.Angles(0, 0, st.roll))
			end
		end
		put()
		S.say(copy, "VOLO ROVESCIATO!", c, 0.8)
		S.anim(0.4, function(a)
			st.pos = home.Position:Lerp(A, a)
			put()
		end)
		S.warn(P, 4, 1.1, c)
		local bag = { fx = item.fx, bag = rec }
		S.seq({
			-- passaggio a testa in giu'
			{ 0.4, function()
				if not copy.Parent then
					return
				end
				S.anim(1.2, function(a)
					st.pos = A:Lerp(B, a)
					if a < 0.25 then
						st.roll = math.pi * S.ease.inOut(a / 0.25)
					elseif a > 0.8 then
						st.roll = math.pi * (1 - S.ease.inOut((a - 0.8) / 0.2))
					else
						st.roll = math.pi
					end
					put()
				end)
			end },
			{ 0.85, function()
				if copy.Parent then
					S.say(copy, "OPS, LA MERENDA!", cW, 0.7)
				end
			end },
			-- dalla cabina aperta cadono thermos e panino
			{ 0.95, function()
				if not (copy.Parent and me.alive) then
					return
				end
				local thermos = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.8, 0.8), color = c, mat = "Metal", life = 1.5 })
				drop(me, rec, thermos, st.pos, P + side * 0.8, 0.4, "TUNK!", 3.5, 3 * k, { knock = 6, fx = bag.fx, bag = rec })
			end },
			{ 1.05, function()
				if not (copy.Parent and me.alive) then
					return
				end
				local bread = S.part({ size = Vector3.new(1.6, 0.6, 1.6), color = BREAD, mat = "Sand", life = 1.5 })
				drop(me, rec, bread, st.pos, P - side * 0.8, 0.4, "PLOF!", 3.5, 3 * k, { knock = 6, slow = 1, fx = bag.fx, bag = rec })
				S.warn(P, 4, 0.7, cW)
			end },
			-- e per ultimo il manuale di volo
			{ 1.2, function()
				if not (copy.Parent and me.alive) then
					return
				end
				local book = S.part({ size = Vector3.new(2.4, 0.7, 3.2), color = BOOK, life = 1.6 })
				S.say(book, "MANUALE DI VOLO", cW, 0.5)
				S.fly(book, st.pos, P + UP * 0.4, 0.55, 2, function()
					S.remove(book, 0.5)
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TONF!", c = BOOK, size = 1.4 })
					S.show("props", P + UP, { mode = "cube", c = cW, n = 10, size = 0.4 })
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 0.5)
					S.hit(me, P, 4, 8 * k, { knock = 14, up = 12, stun = 0.4, fx = item.fx, bag = rec })
				end, 0.7)
			end },
			-- si raddrizza e torna al suo posto
			{ 1.65, function()
				if not copy.Parent then
					return
				end
				local from = st.pos
				st.dir = -d
				S.anim(0.6, function(a)
					st.pos = from:Lerp(home.Position, S.ease.inOut(a))
					put()
				end)
			end },
			{ 2.3, function()
				if copy.Parent then
					copy:Destroy()
				end
				hide(model, false, saved)
				me.firma = nil
			end },
		})
		return true
	end

	return {
		spec = { atk = "fly" },
		onUnit = function(u, rec)
			u.special = { every = 7, range = 45, pause = 2.4, next = G.now() + 0.4, fn = function(me, t)
				return stunt(me, t, rec)
			end }
		end,
		onEnd = function(rec)
			for _, u in ipairs(rec.units or {}) do
				u.firma = nil
			end
		end,
	}
end
