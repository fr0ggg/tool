-- CANE DI PALLONCINI (stella L, summon): i cagnolini di palloncini che corrono e ti scoppiano addosso restano.
-- Ogni tanto uno si siede e si mette a gonfiare il collo: "SQUIK! SQUIK! SQUIK!", un palloncino lungo dopo
-- l'altro, il collo cresce ad arco come una giraffa fino a sopra il nemico (il cerchio e' l'avviso). La
-- testa si alza... e "BOING!": una zuccata gommosa che lo stordisce. Poi il collo scoppia palloncino dopo
-- palloncino, "POP! POP! POP!", e l'ultimo scoppio gli fa ancora il solletico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 190)
	local NB = 7

	local function bez(a, b, c, t)
		return a * (1 - t) * (1 - t) + b * 2 * t * (1 - t) + c * t * t
	end

	local function neck(me, t, rec)
		if me.neckBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.neckBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, item.colors[2] or cP)
		local P = S.ground(G.pos(t))
		local R = 4
		local L = 2.4
		S.hold(me, 2.1)
		local A = G.pos(me) + UP * 1.8
		local st = { grow = 0, lift = 0 }
		local balls = {}
		for i = 1, NB do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cP, mat = "SmoothPlastic", transp = 1, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cP, transp = 1, life = L })
		local snout = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP, transp = 1, life = L })
		local function tipAt()
			local T = P + UP * (3 + st.lift)
			local C = (A + T) / 2 + UP * (7 - st.lift * 0.5)
			return T, C
		end
		S.loop(function()
			if not head.Parent then
				return false
			end
			local T, C = tipAt()
			for i = 1, NB do
				local f = i / (NB + 1)
				if balls[i].Parent then
					balls[i].CFrame = CFrame.new(bez(A, C, T, f))
					balls[i].Transparency = (st.grow >= f) and 0.05 or 1
				end
			end
			local tip = bez(A, C, T, st.grow)
			local fw = G.flatDir(A, P)
			head.CFrame = CFrame.new(tip)
			snout.CFrame = CFrame.new(tip + fw * 1.1 - UP * 0.2)
			head.Transparency = (st.grow > 0.05) and 0.05 or 1
			snout.Transparency = head.Transparency
			return S.alive(rec)
		end, L)
		S.warn(P, R, 1.2, c)
		S.anim(0.7, function(a)
			st.grow = a
		end)
		for i = 1, 3 do
			G.after(0.2 * i, function()
				if head.Parent then
					S.say(head, "SQUIK!", cP, 0.3)
				end
			end, "cane squik")
		end
		S.seq({
			{ 0.75, function()
				S.anim(0.3, function(a)
					st.lift = 4 * S.ease.out(a)
				end)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.1, function(a)
					st.lift = 4 * (1 - a)
				end)
				S.show("label", P + UP * 7, { tx = "BOING!", c = cP, size = 1.4 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(me, P, R, 9 * k, { knock = 10, up = 8, stun = 0.6, fx = item.fx, bag = rec })
				S.warn(P, R, 0.6, c)
			end },
			{ 1.4, function()
				-- il collo scoppia dalla testa verso il cane
				for i = NB, 1, -1 do
					G.after((NB - i) * 0.06, function()
						if balls[i].Parent then
							S.fx("pop", { c = cP, pos = balls[i].Position, r = 1.2 })
							S.remove(balls[i])
						end
					end, "cane pop")
				end
				S.say(head, "POP! POP! POP!", cP, 0.6)
				S.fx("pop", { c = cP, pos = head.Position, r = 2 })
				S.remove(head, 0.1)
				S.remove(snout, 0.1)
			end },
			{ 1.85, function()
				if S.alive(rec) and me.alive then
					S.show("confetti", P + UP * 2, { c = cP, c2 = Color3.new(1, 1, 1), n = 10 })
					S.hit(me, P, R, 4 * k, { knock = 6, fx = item.fx, bag = rec })
				end
			end },
			{ 2.3, function()
				me.neckBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 2.1,
				next = G.now() + 0.5,
				fn = function(me, t)
					return neck(me, t, rec)
				end,
			}
		end,
	}
end
