-- PRIMAVERA (stella J, evocazione): lo spiritello della primavera ti segue e ti cura come sempre. Ogni
-- tanto pero' si innamora: accanto al nemico sboccia una margherita gigante (cerchio rosa) e i petali si
-- staccano uno alla volta e gli volano addosso, "M'AMA!", "NON M'AMA!"... L'ultimo petalo dice sempre
-- "M'AMA!": esplode una pioggia di cuoricini e il nemico resta incantato, sbalzato via da un bacione.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local STEM = Color3.fromRGB(90, 180, 80)
	local YELLOW = Color3.fromRGB(255, 215, 60)
	local PETAL = Color3.fromRGB(255, 255, 250)
	local N = 5

	local function margherita(me, t, rec)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or PINK)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = P + sd * 3
		local Hh = 5
		me.busy = true
		S.hold(me, 3)
		S.say(me.model, "M'AMA O NON M'AMA?", c, 1)
		S.warn(P, 4, 0.75, c)
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = STEM, life = 3.6 })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = YELLOW, life = 3.6 })
		local petals, gone = {}, {}
		for i = 1, N do
			petals[i] = S.part({ size = Vector3.new(0.7, 2.2, 0.2), color = PETAL, life = 3.6 })
		end
		local function bloom(a)
			local h = Hh * a
			stem.Size = Vector3.new(math.max(0.1, h), 0.5, 0.5)
			stem.CFrame = CFrame.new(Q + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			local top = CFrame.lookAt(Q + UP * h, Q + UP * h - d)
			head.CFrame = top * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, N do
				if petals[i].Parent and not gone[i] then
					petals[i].CFrame = top * CFrame.Angles(0, 0, i * math.pi * 2 / N) * CFrame.new(0, 1.6 * a, -0.1)
				end
			end
		end
		S.anim(0.6, function(a)
			bloom(S.ease.back(a))
		end)
		-- i petali volano uno alla volta (il cerchio rosa resta acceso)
		G.after(0.75, function()
			S.warn(P, 4.5, 2.3, c)
		end, "primavera")
		for i = 1, N do
			G.after(0.75 + i * 0.36, function()
				local p = petals[i]
				if not (S.alive(rec) and me.alive and p.Parent) then
					return
				end
				gone[i] = true
				local txt = (i % 2 == 1) and "M'AMA!" or "NON M'AMA!"
				S.fly(p, p.Position, P + UP * 3, 0.3, 2, function()
					S.remove(p)
					S.show("label", P + UP * (5 + i * 0.3), { tx = txt, c = (i % 2 == 1) and c or PETAL, size = 0.8 })
					S.hit(me, P, 4, 2 * k, { knock = 3, fx = item.fx, bag = rec })
				end, 1)
			end, "primavera")
		end
		-- finale: cuoricini e bacione
		G.after(0.75 + N * 0.36 + 0.45, function()
			me.busy = nil
			S.fade(stem, 0.5)
			S.fade(head, 0.5)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 8, { tx = "M'AMA!!", c = c, size = 1.4 })
			S.show("glyphs", P + UP * 3, { tx = "♥", c = c, n = 10 })
			S.show("confetti", P + UP * 4, { c = c, c2 = PETAL, n = 16 })
			local n, list = S.hit(me, P, 4.5, 6 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "charm", 1.2)
			end
		end, "primavera")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 0.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return margherita(me, t, rec)
				end,
			}
		end,
	}
end
