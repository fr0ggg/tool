-- PILA DI LIBRI (stella M, build): la torre di libri traballante che lancia pagine resta. In piu' accanto
-- a te si impila una seconda pila di cinque libroni e tu annunci "IL TRUCCO DELLA TOVAGLIA!": a terra si
-- accende il cerchio sul nemico, poi "ZAC!" sfili di colpo il libro piu' in BASSO, che parte rasoterra
-- come un disco da hockey e lo travolge, mentre il resto della pila ricade giusta giusta di un piano:
-- "TUC!". Tre volte di fila, sempre piu' forte. I due libri che restano si inchinano: "TA-DAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(200, 50, 50), Color3.fromRGB(50, 90, 200), Color3.fromRGB(60, 160, 80) }
	local GOLD = Color3.fromRGB(240, 200, 80)
	local H = 0.9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local me = G.pos(u)
				local e = S.enemy(u, 55)
				local d = e and G.flatDir(me, G.pos(e)) or dir
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(me + d * 3 + side * 3)
				local stack, yaw = {}, {}
				for i = 1, 5 do
					stack[i] = S.part({ size = Vector3.new(3.2, H, 2.4), color = item.colors[(i - 1) % 3 + 1] or COLS[(i - 1) % 3 + 1], mat = "Fabric", life = 3.8 })
					yaw[stack[i]] = (math.random() - 0.5) * 0.5
				end
				local st = { fall = 0, wob = 0.03, bow = 0 }
				S.loop(function(dt, t)
					if not stack[1] or not stack[1].Parent then
						return #stack > 0 and S.alive(rec)
					end
					for i = 1, #stack do
						local b = stack[i]
						local w = math.sin(t * 7 + i) * st.wob * i
						local top = (i == #stack) and st.bow or 0
						b.CFrame = CFrame.new(A + UP * (H / 2 + (i - 1) * H + st.fall)) * CFrame.Angles(0, yaw[b], w + top)
					end
					return S.alive(rec)
				end, 3.8)
				S.say(A + UP * 6, "IL TRUCCO DELLA TOVAGLIA!", c, 1)
				local function shot(n, at)
					local P
					G.after(at - 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local t2 = S.enemy(u, 55)
						P = S.ground(t2 and G.pos(t2) or (A + d * 14))
						S.warn(P, 2.6, 0.6, c)
						S.fx("line", { from = A + UP * 0.3, to = P + UP * 0.3, c = c, w = 1.6 })
						st.wob = 0.03 + 0.02 * n
					end, "pila mira")
					G.after(at, function()
						if not (S.alive(rec) and u.alive and P and #stack > 2) then
							return
						end
						local book = table.remove(stack, 1)
						S.show("label", A + UP * 4, { tx = (n == 1) and "ZAC!" or ((n == 2) and "ZAC!!" or "ZAC!!!"), c = c, size = 0.8 + 0.2 * n })
						st.fall = H
						G.after(0.12, function()
							S.anim(0.1, function(a)
								st.fall = H * (1 - a)
							end, function()
								S.show("label", A + UP * 3, { tx = "TUC!", c = Color3.new(1, 1, 1), size = 0.6 })
							end)
						end, "pila tuc")
						local dd = G.flatDir(A, P)
						if dd.Magnitude < 0.1 then
							dd = d
						end
						local from = A + UP * (H / 2)
						local to = P + dd * 4 + UP * (H / 2)
						local prev = from
						local seen = {}
						S.anim(0.25, function(a)
							local now = from:Lerp(to, a)
							if book.Parent then
								book.CFrame = CFrame.new(now) * CFrame.Angles(0, a * 9, 0)
							end
							if u.alive then
								S.sweep(u, prev + UP * 2, now + UP * 2, 2, (3 + n) * k, { knock = 12 + 4 * n, fx = item.fx, bag = rec }, seen)
							end
							prev = now
						end, function()
							S.fade(book, 0.4)
						end)
					end, "pila zac")
				end
				shot(1, 0.8)
				shot(2, 1.45)
				shot(3, 2.1)
				G.after(2.6, function()
					st.wob = 0
					S.say(A + UP * 4, "TA-DAAA!", c, 0.8)
					S.anim(0.3, function(a)
						st.bow = 0.5 * math.sin(a * math.pi)
					end)
				end, "pila inchino")
				G.after(3.1, function()
					for i = 1, #stack do
						S.fade(stack[i], 0.4)
					end
				end, "pila fine")
			end, "pila libri")
		end,
	}
end
