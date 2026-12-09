-- SCHIACCIAMENTO GRAVITAZIONALE (stella T, strike): il cielo pesantissimo che schiaccia chi sta sotto resta.
-- In piu' al nemico spunta legato al polso un PALLONCINO OMAGGIO che galleggia felice. Ma la gravita' sale:
-- "G x1... G x10... G x100!" e il palloncino diventa DI PIOMBO: cade di schianto accanto a lui, "TONF!", e il
-- filo lo inchioda a terra (il cerchio e' l'avviso). Poi la gravita' torna normale: il palloncino torna di
-- gomma, rimbalza in cielo come una pallina, "BOING!", e col filo se lo tira dietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 80, 220)
	local LEAD = Color3.fromRGB(105, 108, 118)
	local STRING = Color3.fromRGB(245, 245, 245)
	local N = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or PURPLE
				local c = G.fxColor(item.fx, cB)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.1
				local ball = S.part({ shape = "Ball", size = Vector3.new(3, 3.6, 3), color = cB, life = L })
				local knot = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cB, life = L })
				local seg = {}
				for i = 1, N do
					seg[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = STRING, life = L })
				end
				-- B = dove sta il palloncino; il filo va dal polso del nemico (se c'e') al nodo
				local st = { B = P + side * 1.5 + UP * 9, float = true, gone = false }
				S.loop(function(dt, tt)
					if st.gone or not ball.Parent then
						return false
					end
					local hand = P + UP * 3
					if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 10 then
						hand = G.pos(e) + side * 0.8
					end
					local B = st.B
					if st.float then
						B = B + UP * math.sin(tt * 3) * 0.4 + side * math.sin(tt * 2) * 0.3
					end
					ball.CFrame = CFrame.new(B)
					local kn = B - UP * 1.9
					knot.CFrame = CFrame.new(kn)
					local prev = hand
					for i = 1, N do
						local s = i / N
						local p = hand:Lerp(kn, s) + side * math.sin(s * math.pi) * (st.float and 0.6 or 0)
						local len = (p - prev).Magnitude
						if len > 0.05 then
							seg[i].Size = Vector3.new(0.12, 0.12, len)
							seg[i].CFrame = CFrame.lookAt((p + prev) / 2, p)
						end
						prev = p
					end
					return true
				end, L)
				S.say(ball, "PALLONCINO OMAGGIO!", cB, 0.8)
				local lk = { Q = P }
				S.seq({
					{ 0.05, function()
						S.show("label", P + UP * 12, { tx = "G x1", c = c, size = 0.7 })
						S.warn(P, 3.6, 0.7, c)
					end },
					{ 0.3, function()
						S.show("label", P + UP * 12, { tx = "G x10", c = c, size = 0.9 })
						ball.Color = LEAD
						ball.Material = Enum.Material.Metal
						knot.Color = LEAD
						S.say(ball, "DI PIOMBO?!", LEAD, 0.6)
					end },
					{ 0.55, function()
						S.show("label", P + UP * 12, { tx = "G x100!", c = c, size = 1.2 })
						st.float = false
						local from = st.B
						local to = P + side * 2.4 + UP * 1.8
						S.anim(0.15, function(a)
							st.B = from:Lerp(to, a * a)
						end)
					end },
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TONF!", c = LEAD, size = 1.3 })
						S.fx("crater", { pos = P + side * 2.4, r = 3 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.6, 7 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 1.1, function()
						lk.Q = P
						if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 10 then
							lk.Q = S.ground(G.pos(e))
						end
						S.warn(lk.Q, 3.6, 0.65, c)
						S.show("label", P + UP * 10, { tx = "G x1: TUTTO NORMALE", c = cB, size = 0.8 })
						ball.Color = cB
						ball.Material = Enum.Material.SmoothPlastic
						knot.Color = cB
						-- si schiaccia come una pallina di gomma prima del rimbalzo
						S.anim(0.6, function(a)
							local q = math.sin(a * math.pi)
							ball.Size = Vector3.new(3 + q * 1.2, 3.6 - q * 1.6, 3 + q * 1.2)
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", lk.Q + UP * 8, { tx = "BOING!", c = cB, size = 1.3 })
						S.hit(u, lk.Q, 3.6, 7 * k, { knock = 4, up = 32, fx = item.fx, bag = rec })
						local from = st.B
						S.anim(0.7, function(a)
							st.B = from + UP * 18 * S.ease.out(a)
						end)
					end },
					{ 2.5, function()
						st.gone = true
						S.fade(ball, 0.4)
						S.fade(knot, 0.4)
						for i = 1, N do
							S.fade(seg[i], 0.4)
						end
					end },
				})
			end, "schiacciamento gravitazionale")
		end,
	}
end
