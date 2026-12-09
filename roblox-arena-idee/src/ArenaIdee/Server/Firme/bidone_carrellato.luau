-- BIDONE CARRELLATO (stella N, mount): sfrecci dentro al bidone a rotelle come sempre. Ogni tanto pero' inchioda, "SKRRT!", si inclina in avanti e il coperchio si spalanca: tre SACCHI
-- DELLA SPAZZATURA rotolano giu' come palle da bowling lungo la corsia accesa, "ROTOLA ROTOLA!". Chi e' in
-- fondo viene travolto: "STRIKE!", e i sacchi scoppiano in una pioggia di coriandoli di carta riciclata
-- che brillano: "PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAG = Color3.fromRGB(40, 45, 50)
	local CLEAN = Color3.fromRGB(120, 210, 255)
	local PAPER = Color3.fromRGB(235, 225, 200)

	local function bowl(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cV = item.colors[1] or Color3.fromRGB(60, 130, 60)
		local c = G.fxColor(item.fx, CLEAN)
		S.hold(me, 2.6)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local len = math.min(30, (P - A).Magnitude + 5)
		local h = S.height(model)
		local L = 3
		local lid = S.lid(model, { size = Vector3.new(h * 0.8, 0.35, h * 0.8), pos = Vector3.new(0, h * 0.55, 0), color = cV })
		S.remove(lid.part, L)
		S.say(model, "SKRRT!", cV, 0.6)
		S.show("smoke", A, { c = Color3.fromRGB(200, 200, 200), n = 4 })
		-- avviso: tre cerchi lungo la corsia
		for i = 1, 3 do
			S.warn(A + d * (len * i / 3), 3, 0.7, c)
		end
		lid:open(0.4, 130)
		local side = Vector3.new(-d.Z, 0, d.X)
		for i = 1, 3 do
			S.seq({ { 0.6 + i * 0.12, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local bag = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.2, 2.4), color = BAG, mat = "Plastic", life = 1.6 })
				local knot = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = BAG, life = 1.6 })
				local lane = side * (i - 2) * 1.2
				local seen = {}
				local last = A + UP * h + lane
				S.anim(0.75, function(a)
					local pos = (A + lane):Lerp(A + lane + d * len, a) + UP * (1.2 + math.abs(math.sin(a * 9)) * (1 - a) * 1.2)
					if a < 0.15 then
						pos = pos:Lerp(A + UP * h + lane, 1 - a / 0.15)
					end
					local roll = CFrame.new(pos) * CFrame.fromAxisAngle(side, -a * 12)
					bag.CFrame = roll
					knot.CFrame = roll * CFrame.new(0, 1.3, 0)
					if a > 0.1 and me.alive then
						S.sweep(me, last, pos, 1.6, 4 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
					end
					last = pos
				end, function()
					S.fade(bag, 0.3)
					S.fade(knot, 0.3)
				end)
			end } })
		end
		S.seq({
			{ 1.2, function()
				S.say(A + d * (len / 2) + UP * 4, "ROTOLA ROTOLA!", cV, 0.6)
			end },
			{ 1.55, function()
				local E = P + d * 1
				S.show("label", E + UP * 6, { tx = "STRIKE!", c = Color3.fromRGB(255, 220, 60), size = 1.4 })
				S.show("props", E + UP, { mode = "ball", c = BAG, c2 = PAPER, n = 8 })
				S.warn(E, 5, 0.6, c)
				lid:close(0.15)
			end },
			{ 2.15, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local E = P + d * 1
				S.show("confetti", E + UP * 4, { c = PAPER, c2 = cV, n = 18 })
				S.show("sparkle", E + UP * 2, { c = CLEAN, n = 10 })
				S.show("label", E + UP * 8, { tx = "PULITO!", c = CLEAN, size = 1.2 })
				S.hit(me, E, 5, 6 * k, { knock = 6, slow = 1.2, fx = item.fx, bag = rec })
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
				every = 6,
				range = 28,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return bowl(me, t, rec)
				end,
			}
		end,
	}
end
