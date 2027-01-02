-- COLOSSO MECCANICO (stella L, summon): il robot alto come un palazzo cammina facendo tremare tutto come
-- sempre. Ogni tanto si ferma e annuncia "CONSEGNA ESPRESSA!": gli si apre lo sportello sul petto e ne esce
-- un NASTRO TRASPORTATORE che si srotola in discesa fino al nemico (il cerchio in fondo avvisa). Sul nastro
-- viaggiano due pacchetti che gli cadono in testa, "TOC!", "TOC!", e poi un PACCO GROSSO con l'etichetta
-- "FRAGILE": giu' di peso, il terreno trema. Il colosso saluta: "FIRMI QUI!" e il nastro si riavvolge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BELT = Color3.fromRGB(45, 45, 50)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local BOX = Color3.fromRGB(200, 150, 90)

	local function deliver(me, t, rec)
		if me.cBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		me.cBusy = true
		S.hold(me, 3.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local h = math.clamp(S.height(me.model), 6, 30)
		local A = S.ground(me.pos) + UP * h * 0.55 + d * 2
		local B = P - d * 2 + UP * 3.5
		local L = 3.6
		local hatch = S.part({ size = Vector3.new(3.2, 3.2, 0.4), color = item.colors[1] or Color3.fromRGB(80, 85, 95), mat = "Metal", life = L })
		local belt = S.part({ size = Vector3.new(2.6, 0.3, 1), color = BELT, life = L })
		local stripes = {}
		for i = 1, 3 do
			stripes[i] = S.part({ size = Vector3.new(2.7, 0.35, 0.3), color = c, neon = true, life = L })
		end
		local P3 = P
		local boxes = {}
		local sizes = { 1.4, 1.4, 3.4 }
		for i = 1, 3 do
			boxes[i] = { part = S.part({ size = Vector3.new(sizes[i], sizes[i], sizes[i]), color = BOX, mat = "Cardboard", transp = 1, life = L }), s = -1 }
		end
		-- ext = quanto e' srotolato il nastro, open = sportello
		local st = { ext = 0, open = 0, roll = 0 }
		S.loop(function(dt)
			if not belt.Parent then
				return false
			end
			st.roll = (st.roll + (dt or 0.03) * 1.2) % 1
			local hinge = S.face(A - UP * 1.6, d)
			hatch.CFrame = hinge * CFrame.Angles(-st.open * 1.7, 0, 0) * CFrame.new(0, 1.6, 0)
			local Bx = A:Lerp(B, st.ext)
			local len = math.max(0.3, (Bx - A).Magnitude)
			local cf = CFrame.lookAt((A + Bx) / 2, Bx)
			belt.Size = Vector3.new(2.6, 0.3, len)
			belt.CFrame = cf
			for i = 1, 3 do
				local f = ((i - 1) / 3 + st.roll) % 1
				stripes[i].CFrame = CFrame.lookAt(A:Lerp(Bx, f) + UP * 0.05, Bx)
				stripes[i].Transparency = (f < st.ext) and 0 or 1
			end
			for i = 1, 3 do
				local b = boxes[i]
				if b.s >= 0 and b.s <= 1 then
					b.part.CFrame = CFrame.lookAt(A:Lerp(B, b.s) + UP * (sizes[i] / 2 + 0.2), B)
				end
			end
			return true
		end, L)
		S.say(me.model, "CONSEGNA ESPRESSA!", cG, 1)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		S.seq({ { 0.3, function()
			S.anim(0.4, function(a)
				st.ext = S.ease.out(a)
			end)
			S.warn(P, 3.5, 1.0, c)
		end } })
		local function send(i, at, ride)
			local b = boxes[i]
			S.seq({
				{ at, function()
					b.s = 0
					b.part.Transparency = 0
					if i == 3 then
						S.say(b.part, "FRAGILE", Color3.fromRGB(230, 40, 40), 1.2)
					end
					S.anim(ride, function(a)
						b.s = a
					end, function()
						b.s = 2
						if not (S.alive(rec) and me.alive) then
							return
						end
						local to = (i == 3) and P3 or P
						S.fly(b.part, B + UP * sizes[i] / 2, to + UP * sizes[i] / 2, 0.22, 1.5, function()
							if not (S.alive(rec) and me.alive) then
								return
							end
							if i == 3 then
								S.show("label", to + UP * 7, { tx = "PACCO GROSSO!", c = cG, size = 1.2 })
								S.fx("quake", { pos = to, r = 5 })
								S.shake(to, 0.8)
								S.hit(me, to, 4.5, 9 * k, { knock = 26, up = 12, fx = item.fx, bag = rec })
							else
								S.show("label", to + UP * 5, { tx = "TOC!", c = cG, size = 0.8 })
								S.hit(me, to, 3.2, 3 * k, { knock = 0, stun = 0.25, fx = item.fx, bag = rec })
							end
							S.fade(b.part, 0.5)
						end)
					end)
				end },
			})
		end
		send(1, 0.6, 0.5)
		send(2, 1.0, 0.5)
		send(3, 1.5, 0.65)
		S.seq({
			{ 1.6, function()
				if S.alive(rec) then
					P3 = S.ground(t.alive and G.pos(t) or P)
					S.warn(P3, 4.5, 0.75, c)
				end
			end },
			{ 2.8, function()
				if me.model and me.model.Parent then
					S.say(me.model, "FIRMI QUI!", cG, 0.8)
				end
				S.anim(0.4, function(a)
					st.ext = 1 - a
				end)
			end },
			{ 3.2, function()
				S.anim(0.2, function(a)
					st.open = 1 - a
				end)
				me.cBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3.4,
				next = G.now() + 0.5,
				fn = function(me, t)
					return deliver(me, t, rec)
				end,
			}
		end,
	}
end
