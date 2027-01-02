-- DENTIFRICIO (stella F, arma): le strisce normali restano. Al primo colpo e poi ogni 6 strizzi il
-- tubetto fino in fondo ("SPREMI!"): parte un grosso bolo alla menta che vola ad arco sul nemico (il
-- cerchio azzurro dice dove cade). Atterra con uno SPLAT e si gonfia in una cupola di schiuma che
-- intrappola chi c'e' dentro e lo rallenta. La cupola trema, lampeggia... e scoppia: "POP! MENTA!",
-- un soffio gelato alla menta che lascia congelato per un attimo chi e' rimasto dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MINT = Color3.fromRGB(120, 230, 210)
	local WHITE = Color3.fromRGB(250, 252, 255)
	local BLUE = Color3.fromRGB(80, 170, 255)

	local function squeeze(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MINT)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 40)
		local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
		local d = G.flatDir(G.pos(u), P)
		-- il tubetto sopra la testa si strizza
		local tube = S.model(item, { height = 2.2 })
		S.remove(tube, 0.8)
		S.anim(0.5, function(a)
			if tube.Parent and u.root then
				S.place(tube, S.face(u.root.Position + UP * 4, d) * CFrame.Angles(math.rad(-80), 0, 0) * CFrame.new(0, 0, math.sin(a * math.pi * 3) * 0.2))
			end
		end)
		S.say(u.model, "SPREMI!", c, 0.6)
		S.warn(P, R, 0.8, BLUE)
		-- il bolo alla menta (bianco con la riga azzurra)
		local blob = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = WHITE, life = 1 })
		local stripe = S.part({ shape = "Ball", size = Vector3.new(2.1, 0.6, 2.1), color = BLUE, neon = true, life = 1 })
		local from = G.pos(u) + UP * 3
		S.anim(0.8, function(a)
			local p = from:Lerp(P + UP, a) + UP * (7 * 4 * a * (1 - a))
			if blob.Parent then
				blob.CFrame = CFrame.new(p)
				stripe.CFrame = CFrame.new(p) * CFrame.Angles(a * 6, 0, a * 3)
			end
		end, function()
			S.remove(blob)
			S.remove(stripe)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "SPLAT!", c = WHITE })
			S.hit(u, P, R, 4 * k, { knock = 6, slow = 2, fx = item.fx, bag = w })
			-- la cupola di schiuma
			local dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = WHITE, mat = "Glass", transp = 0.45, cf = CFrame.new(P), life = 2 })
			S.show("glyphs", P, { tx = "o", c = c, n = 8, mode = "rise", r = R * 0.6, dur = 1.2 })
			S.anim(1.2, function(a)
				if not dome.Parent then
					return
				end
				local g = math.min(1, a * 4)
				local wob = (a > 0.55) and math.sin(a * 60) * 0.4 or 0
				dome.Size = Vector3.new(1, 1, 1) * (R * 2 * g + wob)
				dome.Color = (a > 0.55) and ((math.floor(a * 14) % 2 == 0) and c or WHITE) or WHITE
				-- chi resta dentro arranca
				if math.floor(a * 6) ~= math.floor((a - 0.02) * 6) then
					local list = S.targets(u.team, P, R)
					for i = 1, #list do
						S.status(list[i].u, "slow", 0.5, 0.5, u)
					end
				end
			end, function()
				S.remove(dome)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "POP! MENTA!", c = c, size = 1.3 })
				S.show("sparkle", P, { c = c, n = 14, r = R })
				S.show("ring", P + UP, { c = WHITE, r = R + 1, dur = 0.5 })
				local list = S.targets(u.team, P, R)
				for i = 1, #list do
					S.status(list[i].u, "freeze", 0.8, 1, u)
					S.show("tint", list[i].u, { c = MINT, dur = 0.8 })
				end
				S.hit(u, P, R, 5 * k, { knock = 30, fx = item.fx, bag = w })
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) or w.n % 6 ~= 1 then
				return
			end
			squeeze(ps, item, w)
		end,
	}
end
