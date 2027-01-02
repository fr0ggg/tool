-- SCARPE DA PAGLIACCIO (stella O, mount): saltelli dentro la scarpona da clown travolgendo tutti, come
-- sempre. Ogni tanto pero' la scarpona inchioda: "OPS, LACCIO SLACCIATO!". Il laccione a pois si allunga
-- da solo come un serpentello e lega i piedi del nemico, "LEGATO!" (il cerchio e' l'avviso). Poi la
-- scarpa si guarda attorno: "E L'ALTRA SCARPA?"... eccola che cade dal cielo, proprio su di lui:
-- "SQUIIIK!", con la trombetta, i coriandoli, e un rimbalzo da clown.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local RED = Color3.fromRGB(230, 40, 40)

	local function laces(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cR)
		S.hold(me, 2.6)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local h = S.height(model)
		local L = 2.9
		-- il laccio: cinque pezzi che ondeggiano come un serpentello
		local NS = 5
		local segs = {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.35, 0.2, 1), color = cY, life = L })
		end
		local st = { len = 0, tie = 0 }
		local from = A + UP * (h * 0.55) + d * (h * 0.3)
		S.loop(function(dt, tt)
			if not segs[1].Parent then
				return false
			end
			local to = P + UP * 0.4
			local prev = from
			for i = 1, NS do
				local f = i / NS * st.len
				local q = from:Lerp(to, f) + side * math.sin(tt * 14 + i * 1.3) * 0.7 * (1 - st.tie) + UP * math.sin(f * math.pi) * 1.5
				if i == NS and st.tie > 0 then
					q = to + Vector3.new(math.cos(tt * 10), 0, math.sin(tt * 10)) * 1.1
				end
				local m = (prev - q).Magnitude
				segs[i].Size = Vector3.new(0.35, 0.2, math.max(0.1, m))
				if m > 0.01 then
					segs[i].CFrame = CFrame.lookAt((prev + q) / 2, q)
				end
				prev = q
			end
			return S.alive(rec)
		end, L)
		S.say(model, "OPS, LACCIO SLACCIATO!", cY, 0.7)
		S.warn(P, 4.5, 0.7, c)
		S.anim(0.5, function(a)
			st.len = S.ease.out(a)
		end)
		local shoe
		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.tie = 1
				S.show("label", P + UP * 5, { tx = "LEGATO!", c = cY, size = 0.9 })
				local n, list = S.hit(me, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, n do
					S.status(list[i].u, "glue", 1.4)
				end
				S.warn(P, 4.5, 1.1, c)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(P + UP * 7, "E L'ALTRA SCARPA?", cR, 0.8)
				shoe = S.model(item, { scale = 0.7 })
				local yaw = CFrame.lookAt(P, P - d)
				S.place(shoe, yaw + UP * 22)
				S.anim(0.9, function(a)
					if shoe.Parent then
						S.place(shoe, yaw * CFrame.Angles(0, a * 2 * math.pi, 0) + UP * (22 * (1 - a * a)))
					end
				end)
			end },
			{ 1.8, function()
				for i = 1, NS do
					S.fade(segs[i], 0.3)
				end
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SQUIIIK!", c = cR, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = cR, c2 = cY, n = 20, r = 4 })
				S.show("ring", P + UP * 0.5, { c = cY, r = 4.5, n = 2 })
				S.shake(P, 0.6)
				S.fx("thud", { pos = P, r = 4.5 })
				S.hit(me, P, 4.5, 9 * k, { knock = 14, up = 9, fx = item.fx, bag = rec })
				-- rimbalzo da clown e via
				if shoe and shoe.Parent then
					local yaw = CFrame.lookAt(P, P - d)
					S.anim(0.6, function(a)
						if shoe.Parent then
							S.place(shoe, yaw * CFrame.Angles(0, 0, a * 0.8) + d * (a * 6) + UP * (8 * 4 * a * (1 - a)))
						end
					end, function()
						S.remove(shoe)
					end)
					S.remove(shoe, 1)
				end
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
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return laces(me, t, rec)
				end,
			}
		end,
	}
end
