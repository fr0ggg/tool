-- CICOGNA (stella H, evocazione): la cicogna cura gli amici come sempre. Ogni tanto pero' dietro al nemico
-- spunta un camino di mattoni con un grosso nido in cima: la cicogna ci si posa su una zampa sola e batte
-- il becco "CLAC! CLAC! CLAC!" (a terra si accende il cerchio). Al terzo CLAC il nido si ribalta e cade
-- in testa al nemico: "CRASH!", rametti dappertutto e lui resta impigliato. "CASA NUOVA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(170, 70, 50)
	local TWIG = Color3.fromRGB(130, 95, 55)

	local function chimney(me, t, rec)
		if me.nest or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(230, 60, 50))
		me.nest = true
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local B = P + d * 5
		local H = 10
		local st = { rise = 0, tilt = 0 }
		local stack = S.part({ size = Vector3.new(2.6, H, 2.6), color = BRICK, mat = "Brick", life = 3.6 })
		local nest = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 4.2, 4.2), color = TWIG, mat = "Grass", life = 3.6 })
		local function put()
			local y = -H + (H + 0.6) * st.rise
			if stack.Parent then
				stack.CFrame = CFrame.new(B + UP * (y + H / 2))
			end
			if nest.Parent and st.tilt >= 0 then
				nest.CFrame = CFrame.new(B + UP * (y + H + 0.6)) * CFrame.Angles(math.rad(st.tilt), 0, 0)
					* CFrame.Angles(0, 0, math.rad(90))
			end
		end
		put()
		S.fx("uproot", { pos = B, r = 2 })
		S.anim(0.5, function(a)
			st.rise = S.ease.out(a)
			put()
		end)
		-- la cicogna vola sul nido
		local from, h0 = me.pos, me.hover or 6
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = from:Lerp(B, S.ease.inOut(a))
				me.hover = h0 + (H + 1.5 - h0) * a
				me.facing = -d
			end
		end)
		S.warn(P, 4.5, 1.6, c)
		for i = 1, 3 do
			G.after(0.5 + i * 0.35, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", B + UP * (H + 4), { tx = "CLAC!", c = Color3.new(1, 1, 1), size = 0.6 + i * 0.15 })
				S.show("ring", B + UP * (H + 1), { c = c, r = 2 + i })
				S.pose(me.model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.1)
				G.after(0.15, function()
					S.pose(me.model, "Head", CFrame.new(), 0.1)
				end, "cicogna")
				S.anim(0.2, function(a)
					st.tilt = math.sin(a * math.pi) * 8 * i
					put()
				end)
			end, "cicogna")
		end
		S.say(me.model, "SU UNA ZAMPA!", c, 0.7)
		S.seq({
			-- il nido si ribalta e cade
			{ 1.75, function()
				if not (S.alive(rec) and nest.Parent) then
					return
				end
				st.tilt = -1
				S.fly(nest, nest.Position, P + UP * 0.8, 0.3, 2, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 5, { tx = "CRASH!", c = TWIG, size = 1.2 })
					S.show("props", P + UP * 1.5, { mode = "cyl", c = TWIG, n = 10, size = 0.35 })
					S.fx("thud", { pos = P, r = 3 })
					local _, list = S.hit(me, P, 4.5, 8 * k, { knock = 8, up = 6, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.2, 1, me)
					end
				end, 1)
			end },
			{ 2.3, function()
				if me.model and me.model.Parent then
					S.say(me.model, "CASA NUOVA!", c, 0.8)
				end
				me.hover = h0
			end },
			-- il camino torna giu'
			{ 2.7, function()
				S.anim(0.5, function(a)
					st.rise = 1 - a
					put()
				end, function()
					me.nest = nil
				end)
				S.fade(nest, 0.6)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.cicN = (rec.cicN or 0) + 1
			u.special = {
				every = 9,
				range = 45,
				next = G.now() + 0.4 + (rec.cicN - 1) * 3,
				fn = function(me, t)
					return chimney(me, t, rec)
				end,
			}
		end,
	}
end
