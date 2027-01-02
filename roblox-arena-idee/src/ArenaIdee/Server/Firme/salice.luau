-- SALICE (stella H, arma): le frustate a giro con le fronde restano. Al primo colpo e poi ogni quattro il
-- salice si mette a piangere ("SNIF... SNIF..."): sopra il nemico pende dal nulla una tenda di fronde verdi
-- che scende tutta attorno a lui (cerchio verde). Le fronde si chiudono come un sipario, "FRUSH!", e lo
-- frustano rallentandolo; poi cadono tre lacrimoni azzurri e la tenda si riapre di scatto: "SCIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(150, 200, 90)
	local TEAR = Color3.fromRGB(110, 190, 255)
	local N = 8
	local RAD = 4
	local LEN = 7

	local function curtain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local e = S.enemy(u, 28)
		local P = e and S.ground(G.pos(e)) or S.front(u, 10, ps.aim)
		S.warn(P, RAD, 0.8, c)
		S.say(u.model, "SNIF... SNIF...", TEAR, 0.8)
		local fr = {}
		for i = 1, N do
			fr[i] = S.part({ size = Vector3.new(0.35, LEN, 0.35), color = c, mat = "Grass", life = 2.4 })
		end
		local drop, sway = 16, 0
		local function put()
			for i = 1, N do
				local a = i * math.pi * 2 / N
				local d = Vector3.new(math.cos(a), 0, math.sin(a))
				local top = P + d * RAD + UP * (LEN + drop)
				local bottom = P + d * (RAD - sway) + UP * drop
				if fr[i].Parent then
					fr[i].CFrame = CFrame.lookAt((top + bottom) / 2, bottom) * CFrame.Angles(math.pi / 2, 0, 0)
				end
			end
		end
		put()
		-- la tenda scende
		S.anim(0.5, function(a)
			drop = 16 * (1 - S.ease.out(a))
			put()
		end)
		S.seq({
			{ 0.8, function()
				S.anim(0.12, function(a)
					sway = RAD * 0.9 * a
					put()
				end)
				S.show("label", P + UP * 6, { tx = "FRUSH!", c = c, size = 1 })
				S.hit(u, P, RAD, 7 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = w })
			end },
			{ 1.0, function()
				for j = 1, 3 do
					local off = Vector3.new(math.cos(j * 2.1), 0, math.sin(j * 2.1)) * 1.2
					local t = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = TEAR, transp = 0.2, mat = "Glass", life = 1 })
					S.fly(t, P + off + UP * 9, P + off, 0.4 + j * 0.08, 0, function()
						S.remove(t)
					end)
				end
				S.say(P + UP * 8, "BUAAA!", TEAR, 0.6)
				S.warn(P, RAD + 1, 0.5, TEAR)
			end },
			{ 1.5, function()
				S.anim(0.15, function(a)
					sway = RAD * 0.9 - RAD * 2 * S.ease.out(a)
					put()
				end)
				S.show("label", P + UP * 5, { tx = "SCIAF!", c = c, size = 1.1 })
				S.hit(u, P, RAD + 1, 4 * k, { knock = 40, fx = item.fx, bag = w })
			end },
			{ 1.8, function()
				S.anim(0.4, function(a)
					drop = 12 * a
					put()
				end, function()
					for i = 1, N do
						S.remove(fr[i])
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			local n = w.n or 1
			if n == 1 or n % 4 == 0 then
				curtain(ps, item, w)
			end
		end,
	}
end
