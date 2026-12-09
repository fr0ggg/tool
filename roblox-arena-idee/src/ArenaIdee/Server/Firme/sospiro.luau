-- SOSPIRO (stella K, forza): il sospirone che spinge via resta. Al primo uso e poi ogni terzo ti spunta in
-- bocca una TROMBETTA DA FESTA arrotolata. Il primo "uff..." e' troppo debole: si srotola a meta' e si
-- riarrotola mogia. Poi per terra si accende la corsia fino al nemico, prendi fiato e "UUUFFAAA!": la
-- trombetta si srotola tutta di colpo, gli arriva in faccia con un "PRRRT!" e lo spinge via lento lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(150, 210, 255)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local PINK = Color3.fromRGB(255, 140, 190)

	local function blower(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.sighBusy = G.now() + 2.8
		local k = S.mul(item)
		local cA = item.colors[2] or SKY
		local cB = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, cA)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 40)
			local d = S.dir(u, ps.aim)
			if e then
				local dd = G.flatDir(G.pos(u), G.pos(e))
				if dd.Magnitude > 0.1 then
					d = dd
				end
			end
			local M = G.pos(u) + d * 1.6 + UP * 1.2
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 16))
			local E = P + UP * 3
			local len = math.clamp((E - M).Magnitude, 6, 32)
			local dirL = (E - M).Unit
			local side = Vector3.new(-d.Z, 0, d.X)
			local life = 2.5
			local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.5, 0.5), color = PINK, life = life })
			local stripA = S.part({ size = Vector3.new(0.45, 0.08, 1), color = cA, life = life })
			local stripB = S.part({ size = Vector3.new(0.45, 0.08, 1), color = cB, life = life })
			local roll = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2, 2), color = cA, life = life })
			-- st.f = quanto e' srotolata (0..1), st.flap = sventolio della punta
			local st = { f = 0.05, flap = 0 }
			local function tipAt(f)
				return M + dirL * (len * f)
			end
			S.loop(function(dt, t)
				if not roll.Parent then
					return false
				end
				local L = math.max(0.3, len * st.f)
				local wave = math.sin(t * 25) * st.flap
				local cf = CFrame.lookAt(M, M + dirL) * CFrame.Angles(wave * 0.05, 0, 0)
				mouth.CFrame = cf * CFrame.new(0, 0, 0.4) * CFrame.Angles(0, math.pi / 2, 0)
				stripA.Size = Vector3.new(0.45, 0.08, L)
				stripB.Size = Vector3.new(0.45, 0.08, L)
				stripA.CFrame = cf * CFrame.new(-0.22, 0, -L / 2)
				stripB.CFrame = cf * CFrame.new(0.22, 0, -L / 2)
				local r = 0.4 + (1 - st.f) * 1.4
				roll.Size = Vector3.new(0.9, r, r)
				roll.CFrame = cf * CFrame.new(0, -r / 2 + 0.05 + wave * 0.4, -L) * CFrame.Angles(t * 6, 0, 0)
				return t < life
			end, life)
			S.say(u.model, "uff...", cA, 0.6)
			S.anim(0.4, function(a)
				st.f = 0.05 + 0.3 * S.ease.out(a)
			end, function()
				S.say(roll, "pfff...", cB, 0.5)
				S.anim(0.3, function(a)
					st.f = 0.35 - 0.25 * a
				end)
			end)
			S.seq({
				{ 0.35, function()
					-- la corsia: tre cerchietti fino al nemico
					for i = 1, 3 do
						S.warn(S.ground(M + d * (len * i / 3)), 2.6, 0.85, c)
					end
				end },
				{ 0.75, function()
					S.say(u.model, "UUUFFAAA!", c, 0.8)
					S.show("smoke", M, { c = WHITE, n = 5 })
				end },
				{ 1.2, function()
					if not u.alive then
						return
					end
					local seen = {}
					local last = tipAt(st.f)
					local f0 = st.f
					S.anim(0.25, function(a)
						st.f = f0 + (1 - f0) * a
						local now = tipAt(st.f)
						if u.alive then
							S.sweep(u, last, now, 2.6, 5 * k, { knock = 35, slow = 1.5, fx = item.fx, bag = w }, seen)
						end
						last = now
					end, function()
						st.flap = 1
						S.show("label", E + UP * 3, { tx = "PRRRT!", c = PINK, size = 1.3 })
						S.show("confetti", E, { c = cA, c2 = PINK, n = 12 })
						if u.alive then
							S.hit(u, P, 3.2, 2 * k, { knock = 20, slow = 1.5, fx = item.fx, bag = w })
						end
					end)
				end },
				{ 1.9, function()
					st.flap = 0
					S.anim(0.35, function(a)
						st.f = 1 - 0.95 * a
					end)
				end },
				{ 2.15, function()
					S.fade(mouth, 0.3)
					S.fade(stripA, 0.3)
					S.fade(stripB, 0.3)
					S.fade(roll, 0.3)
				end },
			})
		end, "sospiro")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.sighBusy or 0) then
				return
			end
			blower(ps, item, w)
		end,
	}
end
