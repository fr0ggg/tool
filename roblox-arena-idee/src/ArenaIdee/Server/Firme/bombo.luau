-- BOMBO (stella G, evocazione): il bombo ciccione ti ronza intorno e ti cura come sempre, ma ogni tanto
-- decide di fare il bombardiere: "BZZZ... SU, SU!" vola alto sopra il nemico (cerchio giallo a terra),
-- sbatte le alucce sempre piu' piano ("BZ... BZ... ZZ?"), si accorge di essere troppo cicciottello e
-- "OPS!" precipita come un sacco di pelo: "PLOF!". Rimbalza, si scuote e torna da te tutto contento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function bomb(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local yellow = item.colors[1] or Color3.fromRGB(255, 205, 40)
		local black = item.colors[2] or Color3.fromRGB(30, 25, 20)
		local fxc = G.fxColor(item.fx, yellow)
		S.hold(me, 2.3)
		local from = me.pos
		local h0 = me.hover or 0
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(from, P)
		S.say(model, "BZZZ... SU, SU!", yellow, 0.7)
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(P, S.ease.out(a)))
				me.hover = h0 + (9 - h0) * a
			end
		end)
		G.after(0.2, function()
			if me.alive and S.alive(rec) then
				S.warn(P, 4, 1, fxc)
			end
		end, "bombo avviso")
		-- alucce stanche
		for i = 1, 4 do
			G.after(0.5 + i * 0.12, function()
				if me.alive and model.Parent then
					local s = (i % 2 == 0) and 1 or -1
					S.pose(model, "WingL", CFrame.Angles(0, 0, 0.7 * s), 0.1)
					S.pose(model, "WingR", CFrame.Angles(0, 0, -0.7 * s), 0.1)
				end
			end, "bombo ali")
		end
		G.after(0.65, function()
			if me.alive and model.Parent then
				S.say(model, "BZ... BZ... ZZ?", black, 0.4)
				S.show("glyphs", model, { tx = "...", c = black })
			end
		end, "bombo")
		G.after(1.05, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(model, "OPS!", yellow, 0.4)
			S.anim(0.17, function(a)
				if me.alive then
					me.hover = 9 * (1 - a * a)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLOF!", c = yellow, size = 1.4 })
				S.show("props", P + UP, { mode = "ball", c = yellow, c2 = black, n = 10, size = 0.4 })
				S.show("ring", P, { c = fxc, r = 5, n = 1 })
				S.shake(P, 1)
				S.hit(me, P, 4, 10 * k, { knock = 30, up = 12, stun = 0.5, fx = item.fx, bag = rec })
				-- rimbalzo
				S.anim(0.5, function(a)
					if me.alive then
						me.hover = h0 * a + 4 * math.sin(a * math.pi)
					end
				end, function()
					if me.alive then
						me.hover = h0
						S.pose(model, "WingL", CFrame.new(), 0.2)
						S.pose(model, "WingR", CFrame.new(), 0.2)
						S.say(model, "STO BENE! BZZ!", yellow, 0.7)
					end
				end)
			end)
		end, "bombo caduta")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2, next = G.now() + 0.3, fn = function(me, t)
				return bomb(me, t, rec)
			end }
		end,
	}
end
