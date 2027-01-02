-- MATITA DA FALEGNAME (stella S, throw): la matita piatta che era dietro l'orecchio e si pianta nel nemico
-- resta. In piu' una matitona piatta rossa scende e, come fa il falegname quando conta le assi, segna per
-- terra le TACCHE proprio sotto il nemico: "UNO!", "DUE!", "TRE!", "QUATTRO!", quattro righe dritte che lo
-- punzecchiano. Le tacche lampeggiano (l'avviso) e arriva la riga lunga di traverso che le taglia tutte:
-- "...E CINQUE!", e lo spazza via. Le tacche saltano su contate e la matita torna dietro l'orecchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(205, 45, 40)
	local WOOD = Color3.fromRGB(225, 185, 130)
	local LEAD = Color3.fromRGB(45, 45, 50)
	local NUM = { "UNO!", "DUE!", "TRE!", "QUATTRO!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local body = S.part({ size = Vector3.new(1.6, 0.6, 7), color = cR, life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.6, 1.6), color = cW, mat = "Wood", life = L })
				local lead = S.part({ size = Vector3.new(0.9, 0.3, 0.5), color = LEAD, life = L })
				-- le cinque tacche: quattro dritte e la riga di traverso
				local A, B, marks = {}, {}, {}
				for i = 1, 4 do
					local o = d * ((i - 2.5) * 1.3)
					A[i] = P + o - sd * 3.6 + UP * 0.08
					B[i] = P + o + sd * 3.6 + UP * 0.08
				end
				A[5] = P - d * 3.4 - sd * 4.2 + UP * 0.1
				B[5] = P + d * 3.4 + sd * 4.2 + UP * 0.1
				for i = 1, 5 do
					marks[i] = S.part({ size = Vector3.new(0.6, 0.12, 0.1), color = LEAD, transp = 1, life = L })
				end
				-- tip = punta della matita, go = verso in cui scrive
				local st = { tip = P + UP * 9 - d * 6, go = sd, free = false }
				S.loop(function()
					if not body.Parent then
						return false
					end
					if not st.free then
						local cf = CFrame.lookAt(st.tip, st.tip + st.go) * CFrame.Angles(-0.6, 0, 0)
						tip.CFrame = cf * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi, 0)
						lead.CFrame = cf * CFrame.new(0, 0, -0.7)
						body.CFrame = cf * CFrame.new(0, 0, 4.3)
					end
					return S.alive(rec)
				end, L)
				local function stroke(i, t, dmg, opts, txt)
					G.after(t, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local a0, b0 = A[i], B[i]
						st.go = G.flatDir(a0, b0)
						local from = st.tip
						local seen, last = {}, a0
						S.anim(0.12, function(a)
							st.tip = from:Lerp(a0 + UP * 0.4, a)
						end, function()
							marks[i].Transparency = 0
							S.anim(0.22, function(a)
								local p = a0:Lerp(b0, a)
								st.tip = p + UP * 0.4
								local len = math.max(0.1, (p - a0).Magnitude)
								marks[i].Size = Vector3.new(0.6, 0.12, len)
								marks[i].CFrame = CFrame.lookAt((a0 + p) / 2, p + st.go * 0.01)
								if u.alive then
									S.sweep(u, last, p, 1.8, dmg, opts, seen)
								end
								last = p
							end)
							S.show("label", b0 + UP * 3, { tx = txt, c = (i == 5) and c or cW, size = (i == 5) and 1.3 or 0.8 })
						end)
					end, "matita tacca")
				end
				S.anim(0.35, function(a)
					st.tip = (P + UP * 9 - d * 6):Lerp(A[1] + UP * 2, S.ease.out(a))
				end)
				S.say(P + UP * 5, "MISURA DUE VOLTE...", cR, 0.8)
				S.warn(P, 4, 0.6, c)
				for i = 1, 4 do
					stroke(i, 0.55 + (i - 1) * 0.36, 2 * k, { knock = 3, fx = item.fx, bag = rec }, NUM[i])
				end
				S.seq({
					{ 2.0, function()
						S.say(P + UP * 6, "...CONTA UNA VOLTA!", cW, 0.6)
						S.warn(P, 4.2, 0.7, c)
						for i = 1, 4 do
							local m = marks[i]
							S.anim(0.6, function(a)
								m.Color = (math.floor(a * 8) % 2 == 0) and c or LEAD
							end)
						end
						local from = st.tip
						S.anim(0.4, function(a)
							st.tip = from:Lerp(A[5] + UP * 3, S.ease.out(a))
						end)
					end },
				})
				stroke(5, 2.55, 9 * k, { knock = 24, up = 10, stun = 0.4, fx = item.fx, bag = rec }, "...E CINQUE!")
				S.seq({
					{ 3.0, function()
						st.free = true
						for i = 1, 5 do
							local m = marks[i]
							local p0 = m.Position
							S.anim(0.3, function(a)
								if m.Parent then
									m.Position = p0 + UP * 1.5 * math.sin(a * math.pi)
								end
							end)
							S.fade(m, 0.4)
						end
						local o = G.pos(u) + UP * 3
						S.fly(body, body.Position, o, 0.4, 3)
						S.fly(tip, tip.Position, o, 0.4, 3)
						S.fly(lead, lead.Position, o, 0.4, 3)
						S.say(P + UP * 4, "DIETRO L'ORECCHIO!", cW, 0.6)
					end },
					{ 3.4, function()
						S.fade(body, 0.2)
						S.fade(tip, 0.2)
						S.fade(lead, 0.2)
					end },
				})
			end, "matita_falegname")
		end,
	}
end
