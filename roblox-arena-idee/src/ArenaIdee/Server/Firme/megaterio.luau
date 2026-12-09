-- MEGATERIO (stella I, evocazione): il bradipo gigante fa da bersaglio e sbadiglia come sempre. Ogni
-- tanto pero' ha fame: dietro al nemico spunta un albero, il megaterio si alza sulle zampe dietro (come i
-- veri bradipi giganti) e lo aggancia con l'artiglio lunghissimo. "UN... PO'... DI... FOGLIE...": tira
-- piano piano, l'albero scricchiola e cade lungo la striscia accesa (l'avviso). "TONF!". Poi "GNAM... ZZZ".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAW = Color3.fromRGB(60, 50, 40)
	local LEAF = Color3.fromRGB(80, 160, 60)

	local function fell(me, t, rec)
		if me.taglia or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 200, 150))
		me.taglia = true
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local H = 13
		local B = P + d * 6
		local axis = UP:Cross(-d).Unit
		local tree = S.prop("tree", "oak", { Color3.fromRGB(110, 75, 45), LEAF }, H)
		S.remove(tree, 3.4)
		local st = { y = -H, ang = 0 }
		local function put()
			if tree.Parent then
				S.place(tree, CFrame.new(B + UP * st.y) * CFrame.fromAxisAngle(axis, st.ang))
			end
		end
		put()
		S.fx("uproot", { pos = B, r = 3 })
		S.anim(0.45, function(a)
			st.y = -H + H * S.ease.out(a)
			put()
		end)
		-- si alza sulle zampe dietro e allunga l'artiglio
		S.pose(me.model, "LegFL", CFrame.Angles(math.rad(-70), 0, 0), 0.4)
		S.pose(me.model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.4)
		S.say(me.model, "UN... PO'... DI... FOGLIE...", c, 1.4)
		local claw = S.part({ size = Vector3.new(0.4, 0.4, 1), color = CLAW, life = 2.2 })
		local stripe = S.part({ size = Vector3.new(4.5, 0.08, H), color = c, neon = true, transp = 0.5, life = 2,
			cf = S.face(B - d * (H / 2) + UP * 0.06, d) })
		S.loop(function(dt, tt)
			if not (claw.Parent and tree.Parent and me.alive) then
				return false
			end
			local A = S.ground(me.pos) + UP * 6
			local top = B + CFrame.fromAxisAngle(axis, st.ang):VectorToWorldSpace(UP) * (H * 0.75)
			claw.Size = Vector3.new(0.4, 0.4, (top - A).Magnitude)
			claw.CFrame = CFrame.lookAt((A + top) / 2, top)
			if stripe.Parent then
				stripe.Transparency = 0.5 - 0.3 * math.abs(math.sin(tt * 8))
			end
			return true
		end, 2)
		S.warn(P, 4, 1.4, c)
		-- tira piano piano: l'albero scricchiola
		S.anim(1.0, function(a)
			st.ang = math.rad(14) * a
			put()
		end)
		S.seq({
			{ 0.7, function()
				if S.alive(rec) then
					S.show("label", B + UP * (H + 2), { tx = "CRIC... CRAC...", c = Color3.fromRGB(200, 160, 110), size = 0.8 })
				end
			end },
			{ 1.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.remove(claw)
				local a0 = st.ang
				S.anim(0.4, function(a)
					st.ang = a0 + (math.rad(86) - a0) * a * a
					put()
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.remove(stripe)
					S.show("label", P + UP * 5, { tx = "TONF!", c = c, size = 1.3 })
					S.show("props", P + UP * 2, { mode = "wedge", c = LEAF, n = 10, size = 0.5 })
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 0.8)
					S.line(me, B + UP * 2, B - d * H + UP * 2, 4.5, 10 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.3, function()
				S.pose(me.model, "LegFL", CFrame.new(), 0.5)
				S.pose(me.model, "LegFR", CFrame.new(), 0.5)
				if tree.Parent then
					S.fade(tree, 0.8)
				end
				if me.model and me.model.Parent then
					S.say(me.model, "GNAM... ZZZ", c, 1)
					S.show("glyphs", G.pos(me) + UP * 6, { tx = "Z", mode = "rise", n = 3, c = Color3.new(1, 1, 1) })
				end
			end },
			{ 3.2, function()
				me.taglia = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 10,
				range = 40,
				next = G.now() + 0.5,
				fn = function(me, t)
					return fell(me, t, rec)
				end,
			}
		end,
	}
end
