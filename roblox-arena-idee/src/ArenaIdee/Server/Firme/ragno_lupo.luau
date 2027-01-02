-- RAGNO LUPO (stella G, evocazione): il ragno lupo corre e morde come sempre. Ma e' una mamma: ogni tanto
-- si pianta, ulula come un lupo ("AUUU!") e dalla schiena le scende una nidiata di ragnetti che corrono a
-- zig-zag verso il nemico (cerchio marrone dove arrivano). Lo circondano e lo mordicchiano tre volte
-- ("MORSICHINI!"), poi tornano di corsa a riaggrapparsi alla mamma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(110, 75, 45)
	local EYE = Color3.fromRGB(255, 220, 90)

	local function brood(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cb = item.colors[1] or BROWN
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(200, 170, 120))
		local P = S.ground(G.pos(t))
		local home = G.pos(me)
		S.hold(me, 2.2)
		me.facing = G.flatDir(home, P)
		S.say(model, "AUUU!", c, 0.8)
		S.warn(P, 4, 0.9, c)
		local babies = {}
		local n = 6
		for i = 1, n do
			babies[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.5, 0.8), color = (i % 2 == 0) and cb or c, life = 2.6 })
		end
		local ring = {}
		for i = 1, n do
			local ang = i * math.pi * 2 / n
			ring[i] = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.6
		end
		-- la corsa a zig-zag dalla schiena della mamma al cerchio
		S.anim(0.9, function(a)
			local m = S.ease.out(a)
			for i = 1, n do
				local b = babies[i]
				if b.Parent then
					local p = (home + UP * 1.5):Lerp(ring[i] + UP * 0.3, m)
					local d = G.flatDir(home, ring[i])
					local zig = Vector3.new(-d.Z, 0, d.X) * math.sin(a * 25 + i) * 0.8 * (1 - a)
					b.CFrame = CFrame.lookAt(p + zig + UP * math.abs(math.sin(a * 30 + i)) * 0.4, p + zig + d)
				end
			end
		end)
		local caught = {}
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 4, { tx = "MORSICHINI!", c = c })
				S.show("glyphs", P + UP, { tx = "*", c = EYE, n = 6, mode = "swirl", dur = 1 })
				local _, list = S.hit(me, P, 4, 5 * k, { knock = 3, slow = 1.5, fx = item.fx, bag = rec })
				for i = 1, #list do
					caught[#caught + 1] = list[i].u
				end
			end },
			{ 1.3, function()
				for i = 1, #caught do
					if caught[i].alive and S.alive(rec) then
						S.hitOne(me, caught[i], 3 * k, { knock = 0, fx = item.fx, bag = rec })
						S.say(caught[i].model, "AHI!", c, 0.4)
					end
				end
			end },
			{ 1.7, function()
				for i = 1, #caught do
					if caught[i].alive and S.alive(rec) then
						S.hitOne(me, caught[i], 3 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
					end
				end
				-- tornano dalla mamma
				for i = 1, n do
					local b = babies[i]
					if b.Parent and model.Parent then
						S.fly(b, b.Position, G.pos(me) + UP * 1.5, 0.5, 2, function()
							S.remove(b)
						end)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 22,
				pause = 2,
				fn = function(me, t)
					return brood(me, t, rec)
				end,
			}
		end,
	}
end
